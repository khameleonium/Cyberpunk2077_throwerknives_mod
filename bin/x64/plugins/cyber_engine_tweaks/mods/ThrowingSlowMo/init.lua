-- ThrowingSlowMo: плавное замедление времени при прицеливании метательным оружием
-- Автор: Илья Ульянов (khameleonium)
-- Поддерживает раздельные проценты замедления: стоя (35%), в прыжке (50%), в подкате/рывке (70%).
-- Полностью уступает приоритет нативным замедлениям игры (Сандевистан, Керензиков, Синаптический ускоритель и др.).

local MOD_NAME = "ThrowingSlowMo"
local REASON = nil
local OTHER_DILATION_KEYS = nil
local MELEE_TARGETING = 9 -- gamePSMMeleeWeapon.Targeting

-- Состояния передвижения из gamePSMDetailedLocomotionStates и gamePSMLocomotionStates
local DET_DASH_SLIDE = {
    [5]  = true, -- Slide
    [6]  = true, -- SlideFall
    [7]  = true, -- Dodge / Dash
    [22] = true, -- DodgeAir / AirDash
}

local DET_JUMP_AIR = {
    [13] = true, -- LadderJump
    [14] = true, -- Fall
    [15] = true, -- AirThrusters
    [16] = true, -- AirHover
    [17] = true, -- SuperheroFall
    [18] = true, -- Jump
    [19] = true, -- DoubleJump
    [20] = true, -- ChargeJump
    [21] = true, -- HoverJump
}

local LOCO_DASH_SLIDE = {
    [6]  = true, -- Dodge / Dash
    [7]  = true, -- DodgeAir / AirDash
    [9]  = true, -- Slide
    [10] = true, -- SlideFall
    [12] = true, -- CrouchDodge
}

local LOCO_KEREZNIKOV = 3 -- gamePSMLocomotionStates.Kereznikov
local LOCO_JUMP = 4       -- gamePSMLocomotionStates.Jump

local defaults = {
    enabled = true,
    standSlowdownPercent = 35,
    jumpSlowdownPercent = 50,
    dashSlideSlowdownPercent = 70,
    rampInMs = 1000,
    rampOutMs = 1000,
    respectOtherSlowMo = true,
    limitConcentration = false,
    maxConcentrationSec = 4.0,
    staminaDrainPerSec = 0,
}

local settings = {
    enabled = defaults.enabled,
    standSlowdownPercent = defaults.standSlowdownPercent,
    jumpSlowdownPercent = defaults.jumpSlowdownPercent,
    dashSlideSlowdownPercent = defaults.dashSlideSlowdownPercent,
    rampInMs = defaults.rampInMs,
    rampOutMs = defaults.rampOutMs,
    respectOtherSlowMo = defaults.respectOtherSlowMo,
    limitConcentration = defaults.limitConcentration,
    maxConcentrationSec = defaults.maxConcentrationSec,
    staminaDrainPerSec = defaults.staminaDrainPerSec,
}

local progress = 0.0
local currentPercent = defaults.standSlowdownPercent
local isApplied = false
local lastDilation = 1.0
local otherSlowMoYieldUntil = 0.0
local concentrationElapsed = 0.0
local concentrationExhausted = false
local isOverlayOpen = false
local psmDefs = nil
local uiDefs = nil
local weaponRightSlot = nil

local function clamp(val, minVal, maxVal)
    if val < minVal then return minVal end
    if val > maxVal then return maxVal end
    return val
end

local function loadSettings()
    local file = io.open("settings.json", "r")
    if not file then return end
    local content = file:read("*a")
    file:close()

    local ok, saved = pcall(json.decode, content)
    if ok and type(saved) == "table" then
        -- Миграция со старого ключа maxSlowdownPercent
        if saved.standSlowdownPercent == nil and saved.maxSlowdownPercent ~= nil then
            settings.standSlowdownPercent = saved.maxSlowdownPercent
        end
        for k, _ in pairs(settings) do
            if saved[k] ~= nil then
                settings[k] = saved[k]
            end
        end
    end
end

local function saveSettings()
    local ok, content = pcall(json.encode, settings)
    if not ok or not content then return end
    local file = io.open("settings.json", "w+")
    if file then
        file:write(content)
        file:close()
    end
end

local function clearDilation(timeSystem)
    if isApplied and timeSystem then
        timeSystem:UnsetTimeDilation(REASON)
    end
    isApplied = false
    lastDilation = 1.0
    progress = 0.0
end

local function isOtherTimeDilationActive(timeSystem, player)
    if not timeSystem then return false end
    if os.clock() < otherSlowMoYieldUntil then
        return true
    end
    for i = 1, #OTHER_DILATION_KEYS do
        if timeSystem:IsTimeDilationActive(OTHER_DILATION_KEYS[i]) then
            return true
        end
    end
    -- Проверяем также Blackboard: активный Сандевистан/Фоторежим или состояние Керензикова
    if player and IsDefined(player) and psmDefs then
        local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), psmDefs)
        if bb then
            if bb:GetInt(psmDefs.TimeDilation) ~= 0 then
                return true
            end
            if bb:GetInt(psmDefs.Locomotion) == LOCO_KEREZNIKOV then
                return true
            end
        end
    end
    -- Если наш мод сейчас НЕ активен, а в движке уже идёт любое другое замедление — уступаем
    if not isApplied and timeSystem:IsTimeDilationActive() then
        return true
    end
    return false
end

local function isInPreGame()
    local ok, preGame = pcall(function()
        local scenario = GetSingleton("inkMenuScenario")
        if not scenario then return false end
        local handler = scenario:GetSystemRequestsHandler()
        if not handler then return false end
        return handler:IsPreGame()
    end)
    return ok and preGame
end

local function isGamePausedOrMenu(timeSystem)
    if isOverlayOpen then return true end
    if timeSystem and timeSystem:IsPausedState() then return true end

    local okPaused, paused = pcall(function()
        local scenario = GetSingleton("inkMenuScenario")
        if not scenario then return false end
        local handler = scenario:GetSystemRequestsHandler()
        if not handler then return false end
        return handler:IsGamePaused()
    end)
    if okPaused and paused then return true end

    if uiDefs then
        local bbUI = Game.GetBlackboardSystem():Get(uiDefs)
        if bbUI and bbUI:GetBool(uiDefs.IsInMenu) then
            return true
        end
    end

    return false
end

-- Возвращает (isAiming, targetSlowdownPercent) с учётом стойки: стоя / прыжок / подкат-рывок
local function getAimingAndTargetPercent(player)
    if not player or not IsDefined(player) or player:IsDead() then
        return false, settings.standSlowdownPercent
    end

    local ts = Game.GetTransactionSystem()
    if not ts then return false, settings.standSlowdownPercent end

    local weapon = ts:GetItemInSlot(player, weaponRightSlot)
    if not weapon or not IsDefined(weapon) then
        return false, settings.standSlowdownPercent
    end

    local okThrow, throwable = pcall(function() return weapon:IsThrowable() end)
    if not okThrow or not throwable then
        return false, settings.standSlowdownPercent
    end

    local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), psmDefs)
    if not bb then return false, settings.standSlowdownPercent end

    if bb:GetBool(psmDefs.MountedToVehicle) then
        return false, settings.standSlowdownPercent
    end

    local meleeState = bb:GetInt(psmDefs.MeleeWeapon)
    if meleeState ~= MELEE_TARGETING then
        return false, settings.standSlowdownPercent
    end

    local locoDet = bb:GetInt(psmDefs.LocomotionDetailed)
    local loco = bb:GetInt(psmDefs.Locomotion)

    -- Приоритет 1: Подкат или рывок (включая воздушный рывок / AirDash)
    if DET_DASH_SLIDE[locoDet] or LOCO_DASH_SLIDE[loco] then
        return true, settings.dashSlideSlowdownPercent
    end

    -- Приоритет 2: Прыжок / в воздухе
    if DET_JUMP_AIR[locoDet] or loco == LOCO_JUMP then
        return true, settings.jumpSlowdownPercent
    end

    -- Приоритет 3: Обычное прицеливание (стоя / ходьба / присед / бег)
    return true, settings.standSlowdownPercent
end

local function setupMenu()
    local nativeSettings = GetMod("nativeSettings")
    if not nativeSettings then return end

    if not nativeSettings.pathExists("/ThrowingSlowMo") then
        nativeSettings.addTab("/ThrowingSlowMo", "Замедление (ножи)")
    end

    if nativeSettings.pathExists("/ThrowingSlowMo/main") then
        nativeSettings.removeSubcategory("/ThrowingSlowMo/main")
    end
    nativeSettings.addSubcategory("/ThrowingSlowMo/main", "Замедление при прицеливании метательным оружием")

    nativeSettings.addSwitch(
        "/ThrowingSlowMo/main",
        "Включить замедление",
        "Плавно замедляет время во время прицеливания метательным оружием (ножи, топоры).",
        settings.enabled,
        defaults.enabled,
        function(state)
            settings.enabled = state
            saveSettings()
            if not state then
                clearDilation(Game.GetTimeSystem())
            end
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Обычное прицеливание стоя (%)",
        "Степень замедления при обычном прицеливании на земле (стоя, при ходьбе, в приседе). По умолчанию: 35%.",
        0,
        100,
        1,
        settings.standSlowdownPercent,
        defaults.standSlowdownPercent,
        function(value)
            settings.standSlowdownPercent = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Прицеливание в прыжке (%)",
        "Степень замедления при прицеливании ножом/топором в прыжке или в воздухе (двойной прыжок, падение). По умолчанию: 50%.",
        0,
        100,
        1,
        settings.jumpSlowdownPercent,
        defaults.jumpSlowdownPercent,
        function(value)
            settings.jumpSlowdownPercent = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Прицеливание в подкате или рывке (%)",
        "Степень замедления при прицеливании во время подката, рывка (Dash) или воздушного рывка (Air Dash). По умолчанию: 70%.",
        0,
        100,
        1,
        settings.dashSlideSlowdownPercent,
        defaults.dashSlideSlowdownPercent,
        function(value)
            settings.dashSlideSlowdownPercent = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Плавность нарастания (мс)",
        "За сколько миллисекунд замедление плавно доходит от 0% до целевого значения при начале прицеливания.",
        0,
        3000,
        50,
        settings.rampInMs,
        defaults.rampInMs,
        function(value)
            settings.rampInMs = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Плавность возврата к норме (мс)",
        "За сколько миллисекунд время плавно возвращается к обычной скорости после броска или отмены прицеливания.",
        0,
        3000,
        50,
        settings.rampOutMs,
        defaults.rampOutMs,
        function(value)
            settings.rampOutMs = value
            saveSettings()
        end
    )

    nativeSettings.addSwitch(
        "/ThrowingSlowMo/main",
        "Не мешать игровым замедлениям",
        "ВКЛ (рекомендуется): если активно или запускается любое замедление самой игры (Сандевистан, Керензиков, Синаптический ускоритель, перки, сканер, Kill-Cam), наш мод мгновенно уступает приоритет и не блокирует нативные способности.",
        settings.respectOtherSlowMo,
        defaults.respectOtherSlowMo,
        function(state)
            settings.respectOtherSlowMo = state
            saveSettings()
        end
    )

    nativeSettings.addSwitch(
        "/ThrowingSlowMo/main",
        "Лимит концентрации (хардкор)",
        "ВЫКЛ (по умолчанию): замедление работает всё время, пока вы целитесь. ВКЛ: ограничивает длительность замедления за одно прицеливание и/или плавно расходует выносливость, после чего время мягко возвращается к норме.",
        settings.limitConcentration,
        defaults.limitConcentration,
        function(state)
            settings.limitConcentration = state
            saveSettings()
        end
    )

    nativeSettings.addRangeFloat(
        "/ThrowingSlowMo/main",
        "Макс. длительность концентрации (сек)",
        "Работает при включённом «Лимите концентрации». Сколько реальных секунд длится замедление за одно прицеливание (0 — без лимита по времени, только по выносливости). По умолчанию: 4.0 с.",
        0.0,
        15.0,
        0.5,
        "%.1f",
        settings.maxConcentrationSec,
        defaults.maxConcentrationSec,
        function(value)
            settings.maxConcentrationSec = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Расход выносливости в замедлении (%/сек)",
        "Работает при включённом «Лимите концентрации». Сколько % выносливости тратится в реальную секунду во время замедления (0 — выносливость не расходуется). Когда выносливость на нуле — замедление плавно отключается.",
        0,
        40,
        5,
        settings.staminaDrainPerSec,
        defaults.staminaDrainPerSec,
        function(value)
            settings.staminaDrainPerSec = value
            saveSettings()
        end
    )
end

registerForEvent("onInit", function()
    REASON = CName.new("ThrowingSlowMo")
    OTHER_DILATION_KEYS = {
        CName.new("timeDilation"),
        CName.new("sandevistan"),
        CName.new("sandevistanVersusSandevistan"),
        CName.new("kereznikov"),
        CName.new("kerenzikov"),
        CName.new("focusMode"),
        CName.new("focusedStatePerkDilation"),
        CName.new("deflect"),
        CName.new("photomode"),
        CName.new("minigame"),
        CName.new("synapticAccelerator"),
        CName.new("KnifeKillCam"),
    }
    weaponRightSlot = TweakDBID.new("AttachmentSlots.WeaponRight")
    local defs = Game.GetAllBlackboardDefs()
    psmDefs = defs.PlayerStateMachine
    uiDefs = defs.UI_System

    loadSettings()
    saveSettings()
    setupMenu()
    currentPercent = settings.standSlowdownPercent

    -- КРИТИЧНО для 100% совместимости с Керензиковым, Синаптическим ускорителем и др.:
    -- ванильный TimeDilationHelper отказывается запускаться, если IsTimeDilationActive() == true.
    -- Поэтому при любом запросе игрового замедления мы мгновенно снимаем наше ThrowingSlowMo ДО запуска ванили!
    Override("TimeDilationHelper", "SetTimeDilationWithProfile", function(requester, profileName, enable, allowMultiple, wrapped)
        if enable and settings.respectOtherSlowMo and isApplied then
            clearDilation(Game.GetTimeSystem())
            otherSlowMoYieldUntil = os.clock() + 0.15
        end
        return wrapped(requester, profileName, enable, allowMultiple)
    end)

    Override("TimeDilationHelper", "SetTimeDilation", function(requester, reason, timeDilation, duration, easeIn, easeOut, allowMultiple, listener, wrapped)
        if settings.respectOtherSlowMo and isApplied and reason ~= REASON then
            clearDilation(Game.GetTimeSystem())
            otherSlowMoYieldUntil = os.clock() + 0.15
        end
        return wrapped(requester, reason, timeDilation, duration, easeIn, easeOut, allowMultiple, listener)
    end)

    print(string.format("%s: initialized (stand=%d%%, jump=%d%%, dashSlide=%d%%, rampIn=%dms, rampOut=%dms)",
        MOD_NAME, settings.standSlowdownPercent, settings.jumpSlowdownPercent,
        settings.dashSlideSlowdownPercent, settings.rampInMs, settings.rampOutMs))
end)

registerForEvent("onOverlayOpen", function()
    isOverlayOpen = true
end)

registerForEvent("onOverlayClose", function()
    isOverlayOpen = false
end)

registerForEvent("onShutdown", function()
    clearDilation(Game.GetTimeSystem())
end)

registerForEvent("onUpdate", function(delta)
    if not REASON or not psmDefs then return end

    local timeSystem = Game.GetTimeSystem()
    if not timeSystem then return end

    if isInPreGame() then
        if isApplied or progress > 0.0 then
            clearDilation(timeSystem)
        end
        return
    end

    if isGamePausedOrMenu(timeSystem) then
        return
    end

    if not settings.enabled then
        if isApplied or progress > 0.0 then
            clearDilation(timeSystem)
        end
        return
    end

    local player = Game.GetPlayer()
    if settings.respectOtherSlowMo and isOtherTimeDilationActive(timeSystem, player) then
        if isApplied or progress > 0.0 then
            clearDilation(timeSystem)
        end
        return
    end

    local dt = clamp(tonumber(delta) or 0.0, 0.0, 0.1)
    local aiming, targetPercent = getAimingAndTargetPercent(player)

    -- Опциональный лимит концентрации (таймер + плавный расход выносливости)
    if aiming then
        if settings.limitConcentration then
            if not concentrationExhausted then
                concentrationElapsed = concentrationElapsed + dt
                if settings.maxConcentrationSec > 0.05 and concentrationElapsed >= settings.maxConcentrationSec then
                    concentrationExhausted = true
                elseif settings.staminaDrainPerSec > 0 and player and IsDefined(player) then
                    local okStam, curStam = pcall(function()
                        return Game.GetStatPoolsSystem():GetStatPoolValue(player:GetEntityID(), gamedataStatPoolType.Stamina, true)
                    end)
                    if okStam and type(curStam) == "number" then
                        if curStam <= 1.0 then
                            concentrationExhausted = true
                        else
                            pcall(function()
                                PlayerStaminaHelpers.ModifyStamina(player, -(settings.staminaDrainPerSec * dt), true)
                            end)
                        end
                    end
                end
            end
            if concentrationExhausted then
                aiming = false
            end
        else
            concentrationElapsed = 0.0
            concentrationExhausted = false
        end
    else
        concentrationElapsed = 0.0
        concentrationExhausted = false
    end

    if aiming then
        if progress <= 0.001 then
            currentPercent = targetPercent
        else
            -- Плавный, но отзывчивый переход между режимами (стоя 35% <-> прыжок 50% <-> рывок/подкат 70%)
            local blend = math.min(1.0, dt * 12.0)
            currentPercent = currentPercent + (targetPercent - currentPercent) * blend
        end

        if targetPercent <= 0 and currentPercent <= 0.5 then
            if isApplied or progress > 0.0 then
                clearDilation(timeSystem)
            end
            return
        end

        if settings.rampInMs <= 0 then
            progress = 1.0
        else
            -- В коротком рывке/подкате или прыжке ускоряем нарастание, чтобы замедление успело раскрыться в полёте
            local effectiveRampMs = settings.rampInMs
            if targetPercent == settings.dashSlideSlowdownPercent and targetPercent > settings.standSlowdownPercent then
                effectiveRampMs = math.min(effectiveRampMs, 220)
            elseif targetPercent == settings.jumpSlowdownPercent and targetPercent > settings.standSlowdownPercent then
                effectiveRampMs = math.min(effectiveRampMs, 350)
            end
            progress = math.min(1.0, progress + dt / (effectiveRampMs / 1000.0))
        end
    else
        if progress > 0.0 then
            if settings.rampOutMs <= 0 then
                progress = 0.0
            else
                progress = math.max(0.0, progress - dt / (settings.rampOutMs / 1000.0))
            end
        end
    end

    if progress > 0.001 and currentPercent > 0.1 then
        -- Плавная S-кривая (smoothstep) для мягкого входа и выхода
        local eased = progress * progress * (3.0 - 2.0 * progress)
        local slowdown = (currentPercent / 100.0) * eased
        local dilation = math.max(0.02, 1.0 - slowdown)

        if not isApplied or math.abs(dilation - lastDilation) >= 0.002 then
            timeSystem:SetTimeDilation(REASON, dilation)
            isApplied = true
            lastDilation = dilation
        end
    elseif isApplied then
        timeSystem:UnsetTimeDilation(REASON)
        isApplied = false
        lastDilation = 1.0
        progress = 0.0
    end
end)
