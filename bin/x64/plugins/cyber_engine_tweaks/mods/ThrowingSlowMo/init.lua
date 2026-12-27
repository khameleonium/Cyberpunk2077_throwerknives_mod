-- ThrowingSlowMo: плавное замедление времени при прицеливании метательным оружием
-- Автор: Илья Ульянов (khameleonium)

local MOD_NAME = "ThrowingSlowMo"
local REASON = nil
local OTHER_DILATION_KEYS = nil
local MELEE_TARGETING = 9 -- gamePSMMeleeWeapon.Targeting

local defaults = {
    enabled = true,
    maxSlowdownPercent = 35,
    rampInMs = 1000,
    rampOutMs = 1000,
    respectOtherSlowMo = true,
}

local settings = {
    enabled = defaults.enabled,
    maxSlowdownPercent = defaults.maxSlowdownPercent,
    rampInMs = defaults.rampInMs,
    rampOutMs = defaults.rampOutMs,
    respectOtherSlowMo = defaults.respectOtherSlowMo,
}

local progress = 0.0
local isApplied = false
local lastDilation = 1.0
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

local function isOtherTimeDilationActive(timeSystem)
    if not timeSystem then return false end
    for i = 1, #OTHER_DILATION_KEYS do
        if timeSystem:IsTimeDilationActive(OTHER_DILATION_KEYS[i]) then
            return true
        end
    end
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

local function isAimingThrowable(player)
    if not player or not IsDefined(player) or player:IsDead() then
        return false
    end

    local ts = Game.GetTransactionSystem()
    if not ts then return false end

    local weapon = ts:GetItemInSlot(player, weaponRightSlot)
    if not weapon or not IsDefined(weapon) then
        return false
    end

    local okThrow, throwable = pcall(function() return weapon:IsThrowable() end)
    if not okThrow or not throwable then
        return false
    end

    local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), psmDefs)
    if not bb then return false end

    if bb:GetBool(psmDefs.MountedToVehicle) then
        return false
    end

    local meleeState = bb:GetInt(psmDefs.MeleeWeapon)
    return meleeState == MELEE_TARGETING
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
        "Макс. замедление (%)",
        "Максимальная степень замедления времени (0% — обычная скорость, 30% — время течёт на 30% медленнее, 100% — почти полная остановка).",
        0,
        100,
        1,
        settings.maxSlowdownPercent,
        defaults.maxSlowdownPercent,
        function(value)
            settings.maxSlowdownPercent = value
            saveSettings()
        end
    )

    nativeSettings.addRangeInt(
        "/ThrowingSlowMo/main",
        "Плавность нарастания (мс)",
        "За сколько миллисекунд замедление плавно доходит от 0% до максимума во время прицеливания.",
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
        "Не перебивать Сандевистан / Керензиков",
        "Если уже активно другое замедление времени (Сандевистан, Керензиков, сканер, фоторежим), мод уступает ему приоритет.",
        settings.respectOtherSlowMo,
        defaults.respectOtherSlowMo,
        function(state)
            settings.respectOtherSlowMo = state
            saveSettings()
        end
    )
end

registerForEvent("onInit", function()
    REASON = CName.new("ThrowingSlowMo")
    OTHER_DILATION_KEYS = {
        CName.new("sandevistan"),
        CName.new("sandevistanVersusSandevistan"),
        CName.new("kereznikov"),
        CName.new("focusMode"),
        CName.new("focusedStatePerkDilation"),
        CName.new("photomode"),
        CName.new("minigame"),
        CName.new("KnifeKillCam"),
    }
    weaponRightSlot = TweakDBID.new("AttachmentSlots.WeaponRight")
    local defs = Game.GetAllBlackboardDefs()
    psmDefs = defs.PlayerStateMachine
    uiDefs = defs.UI_System

    loadSettings()
    saveSettings()
    setupMenu()

    print(MOD_NAME .. ": initialized (slowdown=" .. tostring(settings.maxSlowdownPercent) .. "%, rampIn=" .. tostring(settings.rampInMs) .. "ms, rampOut=" .. tostring(settings.rampOutMs) .. "ms)")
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

    if not settings.enabled or settings.maxSlowdownPercent <= 0 then
        if isApplied or progress > 0.0 then
            clearDilation(timeSystem)
        end
        return
    end

    if settings.respectOtherSlowMo and isOtherTimeDilationActive(timeSystem) then
        if isApplied or progress > 0.0 then
            clearDilation(timeSystem)
        end
        return
    end

    local dt = clamp(tonumber(delta) or 0.0, 0.0, 0.1)
    local player = Game.GetPlayer()
    local aiming = isAimingThrowable(player)

    if aiming then
        if settings.rampInMs <= 0 then
            progress = 1.0
        else
            progress = math.min(1.0, progress + dt / (settings.rampInMs / 1000.0))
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

    if progress > 0.001 then
        -- Плавная S-кривая (smoothstep) для мягкого входа и выхода
        local eased = progress * progress * (3.0 - 2.0 * progress)
        local slowdown = (settings.maxSlowdownPercent / 100.0) * eased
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
