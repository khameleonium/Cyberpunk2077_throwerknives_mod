-- SmartAimLock: точное удержание автоприцела на голове/теле ближайшего врага в заданном радиусе
-- Автор: Илья Ульянов (khameleonium)
-- Совместим с ThrowingSlowMo, KnifeKillCam, ThrowingTechniques и геймпадом.

local MOD_NAME = "SmartAimLock"

local PART_HEAD = 1
local PART_CHEST = 2
local PART_CLOSEST = 3

local WEAPON_THROWABLE = 1
local WEAPON_ALL = 2

local MELEE_TARGETING = 9 -- gamePSMMeleeWeapon.Targeting
local UPPER_AIM = 6       -- gamePSMUpperBodyStates.Aim

local defaults = {
    enabled = true,
    targetPart = PART_CLOSEST,
    aimRadiusDeg = 12,
    maxDistance = 35,
    snapTimeMs = 100,
    weaponMode = WEAPON_THROWABLE,
    autoSwitchOnKill = true,
    onlyHostileOrGangs = true,
    showRadiusCircle = false,
}

local settings = {}
for k, v in pairs(defaults) do settings[k] = v end

-- Runtime state
local lockedTarget = nil
local lockedPart = PART_HEAD
local lockActive = false
local waitAimReleaseAfterKill = false
local losLostTime = 0.0
local isOverlayOpen = false
local psmDefs = nil
local uiDefs = nil
local weaponRightSlot = nil
local killCamReason = nil
local slowMoReason = nil
local staticGroup = nil
local headSlotName = nil
local chestSlotName = nil
local isCurrentlyAiming = false
local loggedLookAtErr = false
local loggedPartsErr = false
local loggedFirstLock = false
local isRu = false

local function detectRussianUI()
    local ok, lang = pcall(function()
        local ss = Game.GetSettingsSystem()
        if not ss then return nil end
        local v = ss:GetVar(CName.new("/language"), CName.new("OnScreen"))
        if not v then return nil end
        local val = v:GetValue()
        if type(val) == "userdata" then return Game.NameToString(val) end
        return tostring(val)
    end)
    if ok and type(lang) == "string" then
        return string.find(string.lower(lang), "ru") ~= nil
    end
    return false
end

local function L(ru, en)
    return isRu and ru or en
end

-- ---------- Утилиты ----------

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function loadSettings()
    local f = io.open("settings.json", "r")
    if not f then return end
    local raw = f:read("*a")
    f:close()
    local ok, saved = pcall(json.decode, raw)
    if ok and type(saved) == "table" then
        for k, _ in pairs(defaults) do
            if saved[k] ~= nil then
                settings[k] = saved[k]
            end
        end
    end
end

local function saveSettings()
    local ok, raw = pcall(json.encode, settings)
    if not ok or not raw then return end
    local f = io.open("settings.json", "w+")
    if f then
        f:write(raw)
        f:close()
    end
end

local function isInPreGame()
    local ok, pre = pcall(function()
        local sc = GetSingleton("inkMenuScenario")
        if not sc then return false end
        local h = sc:GetSystemRequestsHandler()
        return h and h:IsPreGame()
    end)
    return ok and pre == true
end

local function isPausedOrMenu(timeSystem)
    if isOverlayOpen then return true end
    -- ВАЖНО: НЕ проверяем timeSystem:IsPausedState()! В Cyberpunk 2077 IsPausedState() означает лишь
    -- заморозку 24-часовых часов времени суток квестом, а НЕ паузу игры!
    local okP, paused = pcall(function()
        local sc = GetSingleton("inkMenuScenario")
        if not sc then return false end
        local h = sc:GetSystemRequestsHandler()
        return h and h:IsGamePaused()
    end)
    if okP and paused then return true end
    if uiDefs then
        local bbUI = Game.GetBlackboardSystem():Get(uiDefs)
        if bbUI and bbUI:GetBool(uiDefs.IsInMenu) then return true end
    end
    if timeSystem and timeSystem:IsTimeDilationActive() and (timeSystem:GetActiveTimeDilation() or 1.0) <= 0.0001 then
        return true
    end
    return false
end

local function isKillCamActive(player, timeSystem)
    if timeSystem and killCamReason then
        local okD, active = pcall(function() return timeSystem:IsTimeDilationActive(killCamReason) end)
        if okD and active then return true end
    end
    -- Порог > 0.40 м² (~0.63 м), чтобы не срабатывало ложно на небольшой сдвиг камеры от ImmersiveFirstPerson!
    local okC, offset = pcall(function()
        local cam = player and player:GetFPPCameraComponent()
        if not cam then return false end
        local lp = cam:GetLocalPosition()
        return lp and (lp.x * lp.x + lp.y * lp.y + lp.z * lp.z) > 0.40
    end)
    return okC and offset == true
end

local function releaseLock(player)
    if lockActive and player and IsDefined(player) then
        local okB = pcall(function() SmartAimLockBridge.BreakLookAt(player) end)
        if not okB then
            pcall(function()
                local ts = Game.GetTargetingSystem()
                if ts then ts:BreakLookAt(player) end
            end)
        end
    end
    lockedTarget = nil
    lockActive = false
    losLostTime = 0.0
end

local function getSlotPos(target, slotName, fallbackZ)
    if not target or not IsDefined(target) then return nil end
    local ok, vec = pcall(function()
        local sc = target:GetSlotComponent()
        if sc then
            local found, xform = sc:GetSlotTransform(slotName)
            if found and xform then
                local wp = WorldTransform.GetWorldPosition(xform)
                local v = WorldPosition.ToVector4(wp)
                if v and (v.x ~= 0.0 or v.y ~= 0.0 or v.z ~= 0.0) then
                    return { x = v.x, y = v.y, z = v.z }
                end
            end
        end
        return nil
    end)
    if ok and vec then return vec end
    local p = target:GetWorldPosition()
    if not p then return nil end
    return { x = p.x, y = p.y, z = p.z + fallbackZ }
end

local function getHeadPos(target)
    local pos = getSlotPos(target, headSlotName, 1.56)
    if pos then
        -- Слот Head у NPC находится в основании черепа/у подбородка — сдвигаем на +7 см точно в центр лица/головы
        pos.z = pos.z + 0.07
    end
    return pos
end

local function getChestPos(target)
    return getSlotPos(target, chestSlotName, 1.12)
end

local function getPartPos(target, partMode)
    if partMode == PART_CHEST then
        return getChestPos(target)
    end
    return getHeadPos(target)
end

local function angleDegToPoint(camPos, camFwd, pt)
    local dx = pt.x - camPos.x
    local dy = pt.y - camPos.y
    local dz = pt.z - camPos.z
    local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
    if dist < 0.05 then return 0.0, dist end
    local dot = (dx * camFwd.x + dy * camFwd.y + dz * camFwd.z) / dist
    dot = clamp(dot, -1.0, 1.0)
    return math.deg(math.acos(dot)), dist
end

local function hasClearLOS(player, camPos, targetPt)
    local dx = targetPt.x - camPos.x
    local dy = targetPt.y - camPos.y
    local dz = targetPt.z - camPos.z
    local len = math.sqrt(dx * dx + dy * dy + dz * dz)
    if len < 0.4 then return true end
    local s = 0.25 / len
    local e = math.max(0.0, (len - 0.25) / len)
    local fx, fy, fz = camPos.x + dx * s, camPos.y + dy * s, camPos.z + dz * s
    local tx, ty, tz = camPos.x + dx * e, camPos.y + dy * e, camPos.z + dz * e

    local ok, clear = pcall(function()
        return SmartAimLockBridge.HasClearLOS(player, fx, fy, fz, tx, ty, tz)
    end)
    if ok and type(clear) == "boolean" then
        return clear
    end
    return true
end

local function isValidTarget(player, npc)
    if not npc or not IsDefined(npc) then return false end
    local ok, valid = pcall(function()
        if npc:IsPlayer() then return false end
        if not npc:IsA("NPCPuppet") then return false end
        if npc:IsDead() or ScriptedPuppet.IsDefeated(npc) or not ScriptedPuppet.IsActive(npc) then
            return false
        end
        if npc:IsCharacterChildren() then return false end
        if ScriptedPuppet.IsPlayerCompanion(npc) then return false end
        local att = GameObject.GetAttitudeBetween(player, npc)
        if att == EAIAttitude.AIA_Friendly then return false end

        if settings.onlyHostileOrGangs then
            if att == EAIAttitude.AIA_Hostile or npc:IsInCombat() or npc:IsAggressive() then
                return true
            end
            if npc:IsCharacterGanger() or npc:IsPrevention() or npc:IsCharacterPolice() or npc:IsBoss() or npc:IsCharacterCyberpsycho() then
                return true
            end
            return false
        else
            if npc:IsCharacterCivilian() and att ~= EAIAttitude.AIA_Hostile then
                return false
            end
            return true
        end
    end)
    return ok and valid == true
end

-- Проверяет, целится ли игрок разрешённым оружием
local function isPlayerAimingAllowedWeapon(player)
    if not player or not IsDefined(player) or player:IsDead() then return false end
    local ts = Game.GetTransactionSystem()
    if not ts then return false end
    local weapon = ts:GetItemInSlot(player, weaponRightSlot)
    if not weapon or not IsDefined(weapon) then return false end

    local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), psmDefs)
    if not bb then return false end

    local okThrow, isThrowable = pcall(function() return weapon:IsThrowable() end)
    isThrowable = okThrow and isThrowable == true

    if isThrowable then
        return bb:GetInt(psmDefs.MeleeWeapon) == MELEE_TARGETING
    end

    if settings.weaponMode == WEAPON_ALL then
        local okRanged, isRanged = pcall(function() return weapon:IsRanged() end)
        if okRanged and isRanged then
            return bb:GetInt(psmDefs.UpperBody) == UPPER_AIM
        end
    end

    return false
end

-- Поиск ближайшего к центру прицела видимого врага в пределах settings.aimRadiusDeg и settings.maxDistance
local function makeNpcQuery(testedSet)
    local q = nil
    local okQ, qNpc = pcall(function() return Game.TSQ_NPC() end)
    if okQ and qNpc then
        q = qNpc
    else
        q = TargetSearchQuery.new()
        pcall(function() q.searchFilter = Game.TSF_NPC() end)
    end
    q.testedSet = testedSet
    q.maxDistance = settings.maxDistance
    q.ignoreInstigator = true
    return q
end

local function findBestTarget(player, camPos, camFwd)
    local tsys = Game.GetTargetingSystem()
    if not tsys then return nil, PART_HEAD end

    local q = makeNpcQuery(TargetingSet.Complete)

    local parts = nil
    local ok1, r1, r2 = pcall(function() return tsys:GetTargetParts(player, q) end)
    if ok1 then
        if type(r1) == "table" then parts = r1
        elseif type(r2) == "table" then parts = r2 end
    elseif not loggedPartsErr then
        loggedPartsErr = true
        print(MOD_NAME .. ": GetTargetParts err1=" .. tostring(r1))
    end
    if not parts then
        local ok2, a1, a2 = pcall(function() return tsys:GetTargetParts(player, q, {}) end)
        if ok2 then
            if type(a2) == "table" then parts = a2
            elseif type(a1) == "table" then parts = a1 end
        end
    end

    local bestNpc = nil
    local bestPart = PART_HEAD
    local bestAngle = settings.aimRadiusDeg + 0.001
    local seen = {}

    local function evaluateNpc(npc)
        if not isValidTarget(player, npc) then return end
        local okH, h = pcall(function() return tostring(npc:GetEntityID().hash) end)
        if not okH or not h or seen[h] then return end
        seen[h] = true

        local chosenPart = settings.targetPart
        local pt = nil
        local ang = 999.0
        local dist = 999.0

        if settings.targetPart == PART_CLOSEST then
            local hp = getHeadPos(npc)
            local cp = getChestPos(npc)
            local aH, dH = 999.0, 999.0
            local aC, dC = 999.0, 999.0
            if hp then aH, dH = angleDegToPoint(camPos, camFwd, hp) end
            if cp then aC, dC = angleDegToPoint(camPos, camFwd, cp) end
            if aH <= aC then
                chosenPart = PART_HEAD
                pt = hp
                ang = aH
                dist = dH
            else
                chosenPart = PART_CHEST
                pt = cp
                ang = aC
                dist = dC
            end
        else
            chosenPart = settings.targetPart
            pt = getPartPos(npc, chosenPart)
            if pt then
                ang, dist = angleDegToPoint(camPos, camFwd, pt)
            end
        end

        if not pt or dist > settings.maxDistance or dist < 0.8 then return end
        if ang < bestAngle then
            if hasClearLOS(player, camPos, pt) then
                bestAngle = ang
                bestNpc = npc
                bestPart = chosenPart
            end
        end
    end

    -- 1) Проверяем объект прямо под прицелом
    pcall(function()
        local lookObj = tsys:GetLookAtObject(player, false, false)
        if lookObj and IsDefined(lookObj) then
            evaluateNpc(lookObj)
        end
    end)

    -- 2) Проверяем ближайшего к прицелу через встроенный GetObjectClosestToCrosshair (надёжно даже если parts пуст!)
    pcall(function()
        local qVis = makeNpcQuery(TargetingSet.Visible)
        local obj = tsys:GetObjectClosestToCrosshair(player, EulerAngles.new(0.0, 0.0, 0.0), qVis)
        if obj and IsDefined(obj) then
            evaluateNpc(obj)
        end
    end)

    -- 3) Перебираем всех NPC в радиусе дистанции и выбираем ближайшего по углу к центру прицела
    if parts then
        for i = 1, #parts do
            local okP, ent = pcall(function()
                local comp = TS_TargetPartInfo.GetComponent(parts[i])
                return comp and comp:GetEntity() or nil
            end)
            if okP and ent and IsDefined(ent) then
                evaluateNpc(ent)
            end
        end
    end

    return bestNpc, bestPart
end

local function applyLookAt(player, targetPt, angleDeg, timeSystem, targetNpc)
    -- Компенсируем замедление времени (ThrowingSlowMo), чтобы наведение оставалось таким же отзывчивым в слоу-мо
    local dil = 1.0
    if timeSystem then
        local okD, d = pcall(function()
            local d1 = slowMoReason and timeSystem:GetActiveTimeDilation(slowMoReason) or 1.0
            if type(d1) == "number" and d1 > 0.02 and d1 < 0.99 then return d1 end
            return 1.0
        end)
        if okD and type(d) == "number" then dil = d end
    end

    -- Лёгкое упреждение движения цели на 1 кадр (~25 мс), чтобы прицел не отставал от бегущего врага
    local tx, ty, tz = targetPt.x, targetPt.y, targetPt.z
    if targetNpc and IsDefined(targetNpc) then
        pcall(function()
            local v = targetNpc:GetVelocity()
            if v then
                local lead = 0.025 * dil
                tx = tx + v.x * lead
                ty = ty + v.y * lead
                tz = tz + v.z * lead
            end
        end)
    end

    local baseSec = clamp(settings.snapTimeMs / 1000.0, 0.015, 0.40)
    -- Чем ближе прицел к цели, тем жёстче и точнее финальная доводка — без «недоводов»!
    if angleDeg < 1.5 then
        baseSec = 0.008
    elseif angleDeg < 3.5 then
        baseSec = math.min(baseSec, 0.022)
    end
    local effDuration = clamp(baseSec * dil, 0.006, 0.35)

    -- processAsInput = false: нативное прямое доведение угла камеры без мёртвой зоны и погрешности чувствительности мыши!
    local okL, errL = pcall(function()
        SmartAimLockBridge.LookAtTarget(player, tx, ty, tz, effDuration, false)
        lockActive = true
    end)
    if okL then
        if not loggedFirstLock then
            loggedFirstLock = true
            print(string.format("%s: bridge LookAt active (ang=%.1f deg, dur=%.3fs)", MOD_NAME, angleDeg, effDuration))
        end
    elseif not loggedLookAtErr then
        loggedLookAtErr = true
        print(MOD_NAME .. ": SmartAimLockBridge.LookAtTarget ERROR = " .. tostring(errL))
    end
end

-- ---------- Меню настроек (Native Settings UI) ----------

local function setupMenu()
    local ns = GetMod("nativeSettings")
    if not ns then return end

    if not ns.pathExists("/SmartAimLock") then
        ns.addTab("/SmartAimLock", L("Автоприцел", "Smart Aim Lock"))
    end

    if ns.pathExists("/SmartAimLock/main") then
        ns.removeSubcategory("/SmartAimLock/main")
    end
    ns.addSubcategory("/SmartAimLock/main", L("Точное автонаведение при прицеливании", "Precision Target Lock While Aiming"))

    ns.addSwitch(
        "/SmartAimLock/main",
        L("Включить автоприцел", "Enable Smart Aim Lock"),
        L(
            "При удержании прицела захватывает ближайшего к прицелу врага в заданном радиусе и точно удерживает прицел на выбранной части тела, пока вы не отпустите прицел. Автор: Илья Ульянов (khameleonium).",
            "While holding aim, locks onto the nearest visible enemy within the capture radius and tracks the chosen body part until you release aim. Works on both Mouse & Gamepad. Author: Ilya Ulyanov (khameleonium)."
        ),
        settings.enabled,
        defaults.enabled,
        function(v)
            settings.enabled = v
            saveSettings()
            if not v then releaseLock(Game.GetPlayer()) end
        end
    )

    ns.addSelectorString(
        "/SmartAimLock/main",
        L("Куда наводиться", "Target Body Part"),
        L(
            "Выберите точку удержания прицела: строго в голову, строго в тело (грудь) или в ту часть (голова/тело), которая оказалась ближе к прицелу в момент захвата.",
            "Choose which body part to lock onto: strictly Head, strictly Torso (chest), or whichever (Head or Torso) is closest to your crosshair on lock."
        ),
        {
            L("Голова", "Head"),
            L("Тело (грудь)", "Torso (Chest)"),
            L("Ближайшая часть (голова или тело)", "Closest Part (Head or Torso)"),
        },
        settings.targetPart,
        defaults.targetPart,
        function(v)
            settings.targetPart = v
            saveSettings()
        end
    )

    ns.addRangeInt(
        "/SmartAimLock/main",
        L("Радиус захвата цели (°)", "Lock-On Radius (°)"),
        L(
            "Угловой радиус вокруг центра прицела, в пределах которого ищется ближайший враг (не захватывает врагов по краям экрана). Рекомендуется: 10–15°.",
            "Angular radius around the center crosshair to search for the closest enemy (prevents snapping to enemies at screen edges). Recommended: 10–15°."
        ),
        3,
        35,
        1,
        settings.aimRadiusDeg,
        defaults.aimRadiusDeg,
        function(v)
            settings.aimRadiusDeg = v
            saveSettings()
        end
    )

    ns.addRangeInt(
        "/SmartAimLock/main",
        L("Макс. дистанция захвата (м)", "Max Lock-On Distance (m)"),
        L(
            "Максимальное расстояние до врага, на котором срабатывает автонаведение.",
            "Maximum distance to an enemy at which Smart Aim Lock will engage."
        ),
        5,
        60,
        5,
        settings.maxDistance,
        defaults.maxDistance,
        function(v)
            settings.maxDistance = v
            saveSettings()
        end
    )

    ns.addRangeInt(
        "/SmartAimLock/main",
        L("Скорость доводки (мс)", "Snap Speed (ms)"),
        L(
            "За сколько миллисекунд прицел доводится до цели. Меньше (30–60 мс) — почти мгновенный захват; больше (120–200 мс) — более мягкая плавная доводка. По умолчанию: 100 мс.",
            "Milliseconds for the crosshair to snap onto target. Lower (30–60 ms) = near-instant lock; higher (120–200 ms) = smoother tracking. Default: 100 ms."
        ),
        20,
        300,
        10,
        settings.snapTimeMs,
        defaults.snapTimeMs,
        function(v)
            settings.snapTimeMs = v
            saveSettings()
        end
    )

    ns.addSelectorString(
        "/SmartAimLock/main",
        L("Для какого оружия работает", "Weapon Filter"),
        L(
            "Выберите, работает ли автоприцел только на метательном оружии (ножи, топоры) или на любом оружии (включая пистолеты, винтовки и снайперки).",
            "Choose whether Smart Aim Lock applies only to throwable weapons (knives, axes) or to all weapons (including firearms)."
        ),
        {
            L("Только метательное (ножи, топоры)", "Throwables Only (Knives, Axes)"),
            L("Любое оружие (ножи и огнестрел)", "All Weapons (Throwables & Firearms)"),
        },
        settings.weaponMode,
        defaults.weaponMode,
        function(v)
            settings.weaponMode = v
            saveSettings()
        end
    )

    ns.addSwitch(
        "/SmartAimLock/main",
        L("Перехват следующей цели после убийства", "Auto-Switch Target on Kill"),
        L(
            "ВКЛ (по умолчанию): если вы убили захваченного врага, не отпуская прицел, автоприцел сразу переключится на следующего ближайшего врага в радиусе захвата. ВЫКЛ: для новой цели нужно отпустить и снова нажать прицел.",
            "ON (default): if you kill the locked enemy while still holding aim, automatically acquires the next closest enemy within radius. OFF: release and re-aim to lock a new target."
        ),
        settings.autoSwitchOnKill,
        defaults.autoSwitchOnKill,
        function(v)
            settings.autoSwitchOnKill = v
            saveSettings()
        end
    )

    ns.addSwitch(
        "/SmartAimLock/main",
        L("Только враги, банды и патрули", "Hostiles, Gangs & Patrols Only"),
        L(
            "ВКЛ (по умолчанию): захватывает врагов, банды, патрули и полицию, игнорируя мирных прохожих и союзников. ВЫКЛ: может захватывать и нейтральных NPC (кроме мирных жителей, детей и союзников).",
            "ON (default): locks onto hostiles, gangs, patrols, and police while ignoring civilians and allies. OFF: also allows neutral non-civilian NPCs."
        ),
        settings.onlyHostileOrGangs,
        defaults.onlyHostileOrGangs,
        function(v)
            settings.onlyHostileOrGangs = v
            saveSettings()
        end
    )

    ns.addSwitch(
        "/SmartAimLock/main",
        L("Показывать круг радиуса при прицеливании", "Show Lock-On Radius Circle"),
        L(
            "Временно отображает тонкий полупрозрачный круг радиуса захвата вокруг прицела — удобно включить на минуту, чтобы визуально подобрать комфортный «Радиус захвата цели».",
            "Displays a subtle translucent circle around the crosshair while aiming — handy to visually tune your preferred Lock-On Radius."
        ),
        settings.showRadiusCircle,
        defaults.showRadiusCircle,
        function(v)
            settings.showRadiusCircle = v
            saveSettings()
        end
    )
end

-- ---------- Жизненный цикл ----------

registerForEvent("onInit", function()
    local defs = Game.GetAllBlackboardDefs()
    psmDefs = defs.PlayerStateMachine
    uiDefs = defs.UI_System
    weaponRightSlot = TweakDBID.new("AttachmentSlots.WeaponRight")
    killCamReason = CName.new("KnifeKillCam")
    slowMoReason = CName.new("ThrowingSlowMo")
    staticGroup = CName.new("Static")
    headSlotName = CName.new("Head")
    chestSlotName = CName.new("Chest")

    isRu = detectRussianUI()
    loadSettings()
    saveSettings()
    setupMenu()

    print(string.format("%s: initialized (part=%d, radius=%d deg, maxDist=%dm, snap=%dms)",
        MOD_NAME, settings.targetPart, settings.aimRadiusDeg, settings.maxDistance, settings.snapTimeMs))
end)

registerForEvent("onOverlayOpen", function()
    isOverlayOpen = true
end)

registerForEvent("onOverlayClose", function()
    isOverlayOpen = false
end)

registerForEvent("onShutdown", function()
    releaseLock(Game.GetPlayer())
end)

registerForEvent("onUpdate", function(delta)
    if not psmDefs then return end
    local timeSystem = Game.GetTimeSystem()
    local player = Game.GetPlayer()

    if not settings.enabled or isInPreGame() or isPausedOrMenu(timeSystem) then
        isCurrentlyAiming = false
        if lockActive then releaseLock(player) end
        return
    end

    if not player or not IsDefined(player) or player:IsDead() then
        isCurrentlyAiming = false
        releaseLock(player)
        return
    end

    if isKillCamActive(player, timeSystem) then
        isCurrentlyAiming = false
        if lockActive then releaseLock(player) end
        return
    end

    local aiming = isPlayerAimingAllowedWeapon(player)
    isCurrentlyAiming = aiming

    if not aiming then
        waitAimReleaseAfterKill = false
        if lockActive or lockedTarget then
            releaseLock(player)
        end
        return
    end

    local cam = player:GetFPPCameraComponent()
    if not cam then return end
    local mat = cam:GetLocalToWorld()
    local camPosV = Matrix.GetTranslation(mat)
    local camFwdV = Matrix.GetDirectionVector(mat)
    local camPos = { x = camPosV.x, y = camPosV.y, z = camPosV.z }
    local camFwd = { x = camFwdV.x, y = camFwdV.y, z = camFwdV.z }

    local dt = clamp(tonumber(delta) or 0.0, 0.0, 0.1)

    -- Проверяем валидность уже захваченной цели
    if lockedTarget then
        local stillValid = isValidTarget(player, lockedTarget)
        if stillValid then
            local pt = getPartPos(lockedTarget, lockedPart)
            if not pt then
                stillValid = false
            else
                local _, dist = angleDegToPoint(camPos, camFwd, pt)
                if dist > (settings.maxDistance + 5.0) or dist < 0.6 then
                    stillValid = false
                elseif hasClearLOS(player, camPos, pt) then
                    losLostTime = 0.0
                else
                    losLostTime = losLostTime + dt
                    if losLostTime > 0.30 then
                        stillValid = false
                    end
                end
            end
        end

        if not stillValid then
            releaseLock(player)
            if not settings.autoSwitchOnKill then
                waitAimReleaseAfterKill = true
                return
            end
        end
    end

    -- Ищем новую цель в заданном радиусе прицела
    if not lockedTarget and not waitAimReleaseAfterKill then
        local bestNpc, bestPart = findBestTarget(player, camPos, camFwd)
        if bestNpc then
            lockedTarget = bestNpc
            lockedPart = bestPart
            losLostTime = 0.0
        end
    end

    -- Удерживаем точное наведение на выбранной части тела цели
    if lockedTarget then
        -- Если игрок поменял настройку на лету (кроме PART_CLOSEST), сразу учитываем
        if settings.targetPart == PART_HEAD or settings.targetPart == PART_CHEST then
            lockedPart = settings.targetPart
        end
        local pt = getPartPos(lockedTarget, lockedPart)
        if pt then
            local ang = angleDegToPoint(camPos, camFwd, pt)
            applyLookAt(player, pt, ang, timeSystem, lockedTarget)
        end
    end
end)

-- Опциональный полупрозрачный круг радиуса захвата на экране (только при прицеливании и включённом тумблере)
registerForEvent("onDraw", function()
    if not settings.enabled or not settings.showRadiusCircle or not isCurrentlyAiming or isOverlayOpen then
        return
    end
    local w, h = GetDisplayResolution()
    if not w or not h or h <= 0 then return end

    local fovDeg = 80.0
    pcall(function()
        local p = Game.GetPlayer()
        local cam = p and p:GetFPPCameraComponent()
        if cam then
            local f = cam:GetFOV()
            if type(f) == "number" and f > 10.0 and f < 140.0 then
                fovDeg = f
            end
        end
    end)

    local halfFovRad = math.rad(fovDeg * 0.5)
    local radiusRad = math.rad(clamp(settings.aimRadiusDeg, 2, 45))
    local pxRadius = (h * 0.5) * (math.tan(radiusRad) / math.max(0.05, math.tan(halfFovRad)))
    pxRadius = clamp(pxRadius, 12, h * 0.48)

    pcall(function()
        local drawList = ImGui.GetBackgroundDrawList()
        if drawList then
            local col = lockActive and ImGui.GetColorU32(0.25, 0.98, 0.55, 0.55) or ImGui.GetColorU32(1.0, 1.0, 1.0, 0.30)
            ImGui.ImDrawListAddCircle(drawList, w * 0.5, h * 0.5, pxRadius, col, 48, 1.5)
        end
    end)
end)
