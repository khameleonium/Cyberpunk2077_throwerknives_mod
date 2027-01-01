-- KnifeKillCam: киношная камера полёта за снарядом (в духе Bulletstorm)
-- Автор: Илья Ульянов (khameleonium)
-- Поддерживает метательные (реальный снаряд MeleeProjectile) и огнестрел (виртуальный полёт пули по реальному OnHit).
-- Без рейкастов, с блокировкой дёрганья камеры и режимом «пока удерживается прицел».

local MOD_NAME = "KnifeKillCam"
local REASON = nil
local NO_CAMERA_CONTROL_ID = nil
local STATE_IDLE = 0
local STATE_FOLLOW = 1
local STATE_HOLD = 2
local STATE_RETURN = 3

local TARGET_ALL = 1
local TARGET_STRONG = 2
local TARGET_LETHAL = 3

local ORBIT_AUTO = 1
local ORBIT_LEFT_TO_RIGHT = 2
local ORBIT_RIGHT_TO_LEFT = 3
local ORBIT_OFF = 4

local STYLE_SIDE_ORBIT = 1
local STYLE_DYNAMIC_MIX = 2
local STYLE_CLASSIC_CHASE = 3

local defaults = {
    enabled = true,
    holdAimToKeep = true,
    allowAnyDamageableNPC = true,
    alwaysOnLastEnemy = true,
    chancePercent = 100,
    targetFilter = TARGET_LETHAL,
    headshotOnly = false,
    minDistance = 9,
    stopDistance = 0.8,
    holdDuration = 2.2,
    flightCameraStyle = STYLE_SIDE_ORBIT,
    flightSideAngle = 45,
    flightCamDistance = 0.55,
    orbitMode = ORBIT_AUTO,
    orbitDegrees = 120,
    cinematicZoomDeg = 12,
    dutchTiltDeg = 6,
    impactPunch = true,
    flightSlowdown = 90,
    impactSlowdown = 80,
    returnMs = 250,
    fovRestoreMs = 1000,
    -- Типы оружия
    allWeapons = false,
    allowThrowable = true,
    allowPistols = false,
    allowSnipers = false,
    allowRifles = false,
    allowShotguns = false,
    allowSMG = false,
}

local settings = {}
for k, v in pairs(defaults) do settings[k] = v end

-- Runtime state
local state = STATE_IDLE
local activeProjectile = nil
local activeTarget = nil
local playerProjHashes = {}
local lastEvaluatedProjHash = nil
local lastEvaluatedProjTime = 0.0
local launchStartPos = nil
local isVirtualBullet = false
local virtualStartPos = nil
local virtualEndPos = nil
local virtualFlightDuration = 0.4

local projHitConfirmed = false
local projHitElapsed = 0.0
local activeTargetKilled = false
local projectedDamageByTarget = {} -- реальный предпросмотр урона от движка (ProcessProjectionPipeline / FillInDamageBlackboard)
local nameplateDefs = nil
local forcedProjAttack = nil
local pendingOnHitChecks = {} -- отложенная проверка реальной смерти через 0.06с после OnHit (когда HP уже списан!)

local flightElapsed = 0.0
local holdElapsed = 0.0
local returnElapsed = 0.0
local sideSign = 1.0
local orbitSweepSign = -1.0
local activeShotStyle = STYLE_SIDE_ORBIT
local holdStartAzimuth = 0.0
local holdDirFlat = nil
local holdRightFlat = nil
local holdBaseHeight = 0.08
local flightStartDist = 10.0

local lastProjPos = nil
local lastVelDir = nil
local smoothedHeadPos = nil
local holdCamWorldPos = nil
local currentCamWorldPos = nil
local currentCamWorldRot = nil
local returnStartLocalPos = nil
local returnStartLocalRot = nil

local appliedLocalPos = { x = 0.0, y = 0.0, z = 0.0 }
local appliedLocalRot = { i = 0.0, j = 0.0, k = 0.0, r = 1.0 }
local fovActive = false
local fovStart = 80.0
local fovNormal = 80.0
local fovCurrent = 80.0
local fovElapsed = 0.0
local returnStartFOV = 80.0
local virtualHitPos = nil
local isDilationApplied = false
local isPlayerFrozen = false
local isCameraControlLocked = false
local lastAimAssistConfig = nil
local savedAimAssistPreset = nil
local lastDilation = 1.0
local ifpSuspended = false
local isOverlayOpen = false
local aimHeldByAction = {
    CameraAim = false,
    MeleeBlock = false,
}
local aimFallbackActive = false
local uiDefs = nil
local cetVersionNum = 1.39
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

local cameraLockActions = {
    CameraMouseX = true,
    CameraMouseY = true,
    CameraX = true,
    CameraY = true,
    CameraGyroX = true,
    CameraGyroY = true,
    CameraJcmsX = true,
    CameraJcmsY = true,
    right_stick_x = true,
    right_stick_y = true,
}

local aimActions = {
    CameraAim = true,
    MeleeBlock = true,
}

-- ---------- Лёгкая векторная и кватернионная математика ----------

local function vecSub(a, b)
    return { x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }
end

local function vecAdd(a, b)
    return { x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }
end

local function vecScale(a, s)
    return { x = a.x * s, y = a.y * s, z = a.z * s }
end

local function vecLen(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

local function vecNorm(a)
    local l = vecLen(a)
    if l < 0.0001 then return { x = 0.0, y = 1.0, z = 0.0 } end
    return { x = a.x / l, y = a.y / l, z = a.z / l }
end

local function vecDot(a, b)
    return a.x * b.x + a.y * b.y + a.z * b.z
end

local function vecCross(a, b)
    return {
        x = a.y * b.z - a.z * b.y,
        y = a.z * b.x - a.x * b.z,
        z = a.x * b.y - a.y * b.x,
    }
end

local function vecLerp(a, b, t)
    return {
        x = a.x + (b.x - a.x) * t,
        y = a.y + (b.y - a.y) * t,
        z = a.z + (b.z - a.z) * t,
    }
end

local function quatNorm(q)
    local l = math.sqrt(q.i * q.i + q.j * q.j + q.k * q.k + q.r * q.r)
    if l < 0.00001 then return { i = 0.0, j = 0.0, k = 0.0, r = 1.0 } end
    return { i = q.i / l, j = q.j / l, k = q.k / l, r = q.r / l }
end

local function quatConj(q)
    return { i = -q.i, j = -q.j, k = -q.k, r = q.r }
end

local function quatMul(a, b)
    return {
        i = a.r * b.i + a.i * b.r + a.j * b.k - a.k * b.j,
        j = a.r * b.j - a.i * b.k + a.j * b.r + a.k * b.i,
        k = a.r * b.k + a.i * b.j - a.j * b.i + a.k * b.r,
        r = a.r * b.r - a.i * b.i - a.j * b.j - a.k * b.k,
    }
end

local function quatRotateVec(q, v)
    local tx = 2.0 * (q.j * v.z - q.k * v.y)
    local ty = 2.0 * (q.k * v.x - q.i * v.z)
    local tz = 2.0 * (q.i * v.y - q.j * v.x)
    return {
        x = v.x + q.r * tx + (q.j * tz - q.k * ty),
        y = v.y + q.r * ty + (q.k * tx - q.i * tz),
        z = v.z + q.r * tz + (q.i * ty - q.j * tx),
    }
end

local function quatNlerp(a, b, t)
    local dot = a.i * b.i + a.j * b.j + a.k * b.k + a.r * b.r
    local bi, bj, bk, br = b.i, b.j, b.k, b.r
    if dot < 0.0 then
        bi, bj, bk, br = -bi, -bj, -bk, -br
    end
    return quatNorm({
        i = a.i + (bi - a.i) * t,
        j = a.j + (bj - a.j) * t,
        k = a.k + (bk - a.k) * t,
        r = a.r + (br - a.r) * t,
    })
end

local function lookAtQuat(fromPos, toPos)
    local fwd = vecNorm(vecSub(toPos, fromPos))
    local worldUp = (math.abs(fwd.z) > 0.995)
        and { x = 0.0, y = 1.0, z = 0.0 }
        or { x = 0.0, y = 0.0, z = 1.0 }
    local right = vecNorm(vecCross(fwd, worldUp))
    local up = vecCross(right, fwd)

    -- 3x3 матрица поворота REDengine: столбцы [X=right, Y=fwd, Z=up]
    local m00, m01, m02 = right.x, fwd.x, up.x
    local m10, m11, m12 = right.y, fwd.y, up.y
    local m20, m21, m22 = right.z, fwd.z, up.z

    local trace = m00 + m11 + m22
    local i, j, k, r
    if trace > 0.0 then
        local s = 2.0 * math.sqrt(trace + 1.0)
        r = 0.25 * s
        i = (m21 - m12) / s
        j = (m02 - m20) / s
        k = (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = 2.0 * math.sqrt(1.0 + m00 - m11 - m22)
        r = (m21 - m12) / s
        i = 0.25 * s
        j = (m01 + m10) / s
        k = (m02 + m20) / s
    elseif m11 > m22 then
        local s = 2.0 * math.sqrt(1.0 + m11 - m00 - m22)
        r = (m02 - m20) / s
        i = (m01 + m10) / s
        j = 0.25 * s
        k = (m12 + m21) / s
    else
        local s = 2.0 * math.sqrt(1.0 + m22 - m00 - m11)
        r = (m10 - m01) / s
        i = (m02 + m20) / s
        j = (m12 + m21) / s
        k = 0.25 * s
    end
    return quatNorm({ i = i, j = j, k = k, r = r })
end

-- Наклон горизонта («Голландский угол»): поворот вокруг локальной оси +Y (вперёд) камеры
local function applyRollToQuat(q, rollRad)
    if math.abs(rollRad) < 0.0005 then return q end
    local half = rollRad * 0.5
    local qRoll = { i = 0.0, j = math.sin(half), k = 0.0, r = math.cos(half) }
    return quatMul(q, qRoll)
end

-- ---------- Настройки ----------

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

-- ---------- Проверки типов оружия ----------

local function anyRangedEnabled()
    return settings.allWeapons
        or settings.allowPistols
        or settings.allowSnipers
        or settings.allowRifles
        or settings.allowShotguns
        or settings.allowSMG
end

local function isRangedWeaponAllowed(itemType)
    if settings.allWeapons then return true end
    if itemType == gamedataItemType.Wea_Handgun or itemType == gamedataItemType.Wea_Revolver then
        return settings.allowPistols
    end
    if itemType == gamedataItemType.Wea_SniperRifle or itemType == gamedataItemType.Wea_PrecisionRifle then
        return settings.allowSnipers
    end
    if itemType == gamedataItemType.Wea_AssaultRifle or itemType == gamedataItemType.Wea_Rifle then
        return settings.allowRifles
    end
    if itemType == gamedataItemType.Wea_Shotgun or itemType == gamedataItemType.Wea_ShotgunDual then
        return settings.allowShotguns
    end
    if itemType == gamedataItemType.Wea_SubmachineGun
        or itemType == gamedataItemType.Wea_LightMachineGun
        or itemType == gamedataItemType.Wea_HeavyMachineGun then
        return settings.allowSMG
    end
    return false
end

-- ---------- Вспомогательные функции движка ----------

local function registerPlayerInputListeners(player)
    if not player or not IsDefined(player) or player:IsReplacer() then return end
    player:RegisterInputListener(player, "CameraMouseX")
    player:RegisterInputListener(player, "CameraMouseY")
    player:RegisterInputListener(player, "CameraX")
    player:RegisterInputListener(player, "CameraY")
    player:RegisterInputListener(player, "CameraGyroX")
    player:RegisterInputListener(player, "CameraGyroY")
    player:RegisterInputListener(player, "CameraJcmsX")
    player:RegisterInputListener(player, "CameraJcmsY")
    player:RegisterInputListener(player, "right_stick_x")
    player:RegisterInputListener(player, "right_stick_y")
    player:RegisterInputListener(player, "CameraAim")
    player:RegisterInputListener(player, "MeleeBlock")
end

local function breakGamepadTargeting(player, cam)
    local targSys = Game.GetTargetingSystem()
    if targSys and player and IsDefined(player) then
        pcall(function()
            targSys:BreakAimSnap(player)
            targSys:BreakLookAt(player)
        end)
    end
    if cam then
        pcall(function() cam:ResetCurrentGameplayInput() end)
    end
end

local function setCameraControlLocked(lock)
    local player = Game.GetPlayer()
    if lock then
        if isCameraControlLocked then return end
        isCameraControlLocked = true
        if not player or not IsDefined(player) then return end

        local cam = player:GetFPPCameraComponent()
        breakGamepadTargeting(player, cam)

        pcall(function()
            local targSys = Game.GetTargetingSystem()
            if targSys then
                savedAimAssistPreset = targSys:GetAimAssistConfig(player)
            end
        end)
        pcall(function()
            player:ApplyAimAssistSettings(AimAssistSettingConfig.Off)
        end)
        if NO_CAMERA_CONTROL_ID then
            pcall(function()
                Game.GetStatusEffectSystem():ApplyStatusEffect(player:GetEntityID(), NO_CAMERA_CONTROL_ID)
            end)
        end
    else
        if not isCameraControlLocked then return end
        isCameraControlLocked = false
        if not player or not IsDefined(player) then
            savedAimAssistPreset = nil
            return
        end

        if NO_CAMERA_CONTROL_ID then
            pcall(function()
                Game.GetStatusEffectSystem():RemoveStatusEffect(player:GetEntityID(), NO_CAMERA_CONTROL_ID)
            end)
        end
        pcall(function()
            player:ApplyAimAssistSettings(lastAimAssistConfig or AimAssistSettingConfig.Default)
        end)
        if savedAimAssistPreset and not lastAimAssistConfig then
            pcall(function()
                local targSys = Game.GetTargetingSystem()
                if targSys then
                    targSys:SetAimAssistConfig(player, savedAimAssistPreset)
                end
            end)
        end
        pcall(function()
            player:UpdateAimAssistDelayedTask(nil)
        end)
        savedAimAssistPreset = nil
    end
end

local function setIfpSuspended(suspend)
    if ifpSuspended == suspend then return end
    local ok, ifp = pcall(GetMod, "ImmersiveFirstPerson")
    if ok and type(ifp) == "table" and type(ifp.api) == "table" then
        if suspend and type(ifp.api.Disable) == "function" then
            pcall(ifp.api.Disable, MOD_NAME)
            ifpSuspended = true
        elseif not suspend and type(ifp.api.Enable) == "function" then
            pcall(ifp.api.Enable, MOD_NAME)
            ifpSuspended = false
        end
    else
        ifpSuspended = false
    end
end

local function setSlowMo(percent)
    local ts = Game.GetTimeSystem()
    if not ts or not REASON then return end
    -- Снимаем замедление прицеливания ThrowingSlowMo ДО включения Kill-Cam, чтобы движок не потерял наш slow-mo!
    if ts:IsTimeDilationActive(CName.new("ThrowingSlowMo")) then
        ts:UnsetTimeDilation(CName.new("ThrowingSlowMo"))
    end
    -- Разрешаем честное замедление вплоть до 98% (dilation = 0.02), чтобы отлично видеть полёт быстрого ножа (~45-50 м/с)!
    local dilation = math.max(0.02, 1.0 - (percent / 100.0))
    if not isDilationApplied or math.abs(dilation - lastDilation) >= 0.002 or not ts:IsTimeDilationActive(REASON) then
        ts:SetTimeDilation(REASON, dilation)
        isDilationApplied = true
        lastDilation = dilation
    end
end

local function setPlayerSkeletonFreeze(freeze)
    local ts = Game.GetTimeSystem()
    if not ts or not REASON then return end
    if freeze and not isPlayerFrozen then
        ts:SetTimeDilationOnLocalPlayerZero(REASON, 0.001)
        isPlayerFrozen = true
    elseif not freeze and isPlayerFrozen then
        ts:UnsetTimeDilationOnLocalPlayerZero(REASON)
        isPlayerFrozen = false
    end
end

local function clearSlowMo()
    setPlayerSkeletonFreeze(false)
    if isDilationApplied then
        local ts = Game.GetTimeSystem()
        if ts and REASON then
            ts:UnsetTimeDilation(REASON)
        end
    end
    isDilationApplied = false
    lastDilation = 1.0
end

local function getPlayerNormalFOV()
    -- В настройках игры "/graphics/basic/FieldOfView" хранится ГОРИЗОНТАЛЬНЫЙ FOV (70..100),
    -- а FPPCameraComponent:GetFOV()/SetFOV() работает с ВЕРТИКАЛЬНЫМ FOV!
    local hFov = 80.0
    local ok, val = pcall(function()
        local ss = Game.GetSettingsSystem()
        if not ss then return nil end
        local v = ss:GetVar(CName.new("/graphics/basic"), CName.new("FieldOfView"))
        if v then return v:GetValue() end
        return nil
    end)
    if ok and type(val) == "number" and val >= 50.0 and val <= 130.0 then
        hFov = val
    end

    local aspect = 16.0 / 9.0
    local okRes, w, h = pcall(GetDisplayResolution)
    if okRes and type(w) == "number" and type(h) == "number" and w > 0 and h > 0 then
        aspect = w / h
    end

    local vFov = 2.0 * math.deg(math.atan(math.tan(math.rad(hFov * 0.5)) / aspect))
    return vFov
end

local function isAimHeld()
    return aimHeldByAction.CameraAim or aimHeldByAction.MeleeBlock
end

local function isPlayerEngineAiming(player)
    if not player or not IsDefined(player) then return false end
    local ok, aiming = pcall(function() return player:IsAiming() end)
    return ok and aiming
end

local function resetCameraHard()
    local player = Game.GetPlayer()
    if player and IsDefined(player) then
        local cam = player:GetFPPCameraComponent()
        if cam then
            cam:SetLocalPosition(Vector4.new(0.0, 0.0, 0.0, 1.0))
            cam:SetLocalOrientation(Quaternion.new(0.0, 0.0, 0.0, 1.0))
            if fovActive then
                cam:SetFOV((isAimHeld() or isPlayerEngineAiming(player)) and fovStart or fovNormal)
            end
        end
    end
    fovActive = false
    fovElapsed = 0.0
    aimFallbackActive = false
    appliedLocalPos = { x = 0.0, y = 0.0, z = 0.0 }
    appliedLocalRot = { i = 0.0, j = 0.0, k = 0.0, r = 1.0 }
end

local function stopKillCamImmediately()
    setCameraControlLocked(false)
    resetCameraHard()
    clearSlowMo()
    setIfpSuspended(false)
    state = STATE_IDLE
    activeProjectile = nil
    activeTarget = nil
    isVirtualBullet = false
    projHitConfirmed = false
    projHitElapsed = 0.0
    activeTargetKilled = false
    virtualStartPos = nil
    virtualEndPos = nil
    virtualHitPos = nil
    lastProjPos = nil
    lastVelDir = nil
    smoothedHeadPos = nil
    holdCamWorldPos = nil
    currentCamWorldPos = nil
    currentCamWorldRot = nil
    flightElapsed = 0.0
    holdElapsed = 0.0
    returnElapsed = 0.0
end

local function getTargetHeadPos(target)
    if not target or not IsDefined(target) then return nil end

    local ok, headVec = pcall(function()
        local slotComp = target:GetSlotComponent()
        if slotComp then
            local found, xform = slotComp:GetSlotTransform(CName.new("Head"))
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
    if ok and headVec then
        return headVec
    end

    local p = target:GetWorldPosition()
    if not p then return nil end
    return { x = p.x, y = p.y, z = p.z + 1.52 }
end

local function getParentCameraTransform(cam)
    local mat = cam:GetLocalToWorld()
    local posV = Matrix.GetTranslation(mat)
    local curPos = { x = posV.x, y = posV.y, z = posV.z }
    local qNative = Matrix.ToQuat(mat)
    local curRot = quatNorm({ i = qNative.i, j = qNative.j, k = qNative.k, r = qNative.r })

    -- Читаем реальный текущий локальный трансформ камеры, чтобы отдача оружия/ADS не накапливалась
    local lp = cam:GetLocalPosition()
    local lo = cam:GetLocalOrientation()
    local curLocalPos = { x = lp.x, y = lp.y, z = lp.z }
    local curLocalRot = quatNorm({ i = lo.i, j = lo.j, k = lo.k, r = lo.r })

    local parentRot = quatNorm(quatMul(curRot, quatConj(curLocalRot)))
    local rotatedOffset = quatRotateVec(parentRot, curLocalPos)
    local parentPos = vecSub(curPos, rotatedOffset)
    return parentPos, parentRot
end

local function applyWorldCamera(cam, worldPos, worldRot)
    local parentPos, parentRot = getParentCameraTransform(cam)
    local invParentRot = quatConj(parentRot)
    local localPos = quatRotateVec(invParentRot, vecSub(worldPos, parentPos))
    local localRot = quatNorm(quatMul(invParentRot, worldRot))

    cam:SetLocalPosition(Vector4.new(localPos.x, localPos.y, localPos.z, 1.0))
    cam:SetLocalOrientation(Quaternion.new(localRot.i, localRot.j, localRot.k, localRot.r))
    appliedLocalPos = localPos
    appliedLocalRot = localRot
end

local function isValidTarget(target, allowAlreadyDead)
    if not target or not IsDefined(target) then return false end
    if not target:IsA("NPCPuppet") then return false end

    -- Детей, союзников и неуязвимых сюжетных NPC/торговцев поразить нельзя
    local okChild, isChild = pcall(function() return target:IsCharacterChildren() end)
    if okChild and isChild then return false end

    local okFriendly, friendly = pcall(function() return ScriptedPuppet.IsFriendlyTowardsPlayer(target) end)
    if okFriendly and friendly then return false end

    local okInvuln, isInvuln = pcall(function()
        local eid = target:GetEntityID()
        local gms = Game.GetGodModeSystem()
        if gms and gms:HasGodMode(eid, gameGodModeType.Invulnerable) then
            return true
        end
        local ss = Game.GetStatsSystem()
        if ss and ss:GetStatValue(eid, gamedataStatType.IsInvulnerable) > 0.0 then
            return true
        end
        return false
    end)
    if okInvuln and isInvuln then return false end

    if not settings.allowAnyDamageableNPC then
        if target:IsCrowd() or target:IsCharacterCivilian() then return false end
    end

    if not allowAlreadyDead then
        if target:IsDead() then return false end
        local okActive, active = pcall(function() return ScriptedPuppet.IsActive(target) end)
        if okActive and not active then return false end
    end

    return true
end

local function entityHashKey(ent)
    if not ent or not IsDefined(ent) then return nil end
    local ok, h = pcall(function() return tostring(ent:GetEntityID().hash) end)
    if ok and h and h ~= "" then return h end
    return nil
end

local function getTargetPartsSafe(ts, player, q)
    if not ts or not player or not q then return nil end
    local ok1, r1, r2 = pcall(function() return ts:GetTargetParts(player, q) end)
    if ok1 then
        if type(r1) == "table" then return r1 end
        if type(r2) == "table" then return r2 end
    end
    local ok2, a1, a2 = pcall(function() return ts:GetTargetParts(player, q, {}) end)
    if ok2 then
        if type(a2) == "table" then return a2 end
        if type(a1) == "table" then return a1 end
    end
    return nil
end

local function isPlayerProjectile(projectile, eventData, player)
    if not projectile or not IsDefined(projectile) then return false end
    local okUser, isPl = pcall(function()
        local u = projectile.m_user
        return u and IsDefined(u) and u:IsPlayer()
    end)
    if okUser and isPl then return true end

    local h = entityHashKey(projectile)
    if h and playerProjHashes[h] then
        if (os.clock() - playerProjHashes[h]) <= 15.0 then
            return true
        end
        playerProjHashes[h] = nil
    end

    -- Надёжная проверка для переиспользованных снарядов из пула (в т.ч. сразу после Reload All Mods):
    -- если точка вылета в пределах 2.5 м от игрока и у игрока в руках метательное оружие — это точно наш бросок!
    if player and IsDefined(player) then
        local okNear, isNear = pcall(function()
            local w = ScriptedPuppet.GetActiveWeapon(player)
            if not w or not IsDefined(w) or not w:IsThrowable() then return false end
            local sp = eventData and eventData.startPoint or projectile:GetWorldPosition()
            local pp = player:GetWorldPosition()
            if not sp or not pp then return false end
            local dx, dy, dz = sp.x - pp.x, sp.y - pp.y, (sp.z - pp.z)
            return (dx * dx + dy * dy + dz * dz) <= 6.25
        end)
        if okNear and isNear then
            if h then playerProjHashes[h] = os.clock() end
            return true
        end
    end
    return false
end

local function isPositionLineOfSightClear(player, fromPos, toPos, targetEnt)
    local dx = toPos.x - fromPos.x
    local dy = toPos.y - fromPos.y
    local dz = toPos.z - fromPos.z
    local len = math.sqrt(dx * dx + dy * dy + dz * dz)
    if len < 0.4 then return true end

    local s = 0.25 / len
    local e = math.max(0.0, (len - 0.25) / len)
    local fx, fy, fz = fromPos.x + dx * s, fromPos.y + dy * s, fromPos.z + dz * s
    local tx, ty, tz = fromPos.x + dx * e, fromPos.y + dy * e, fromPos.z + dz * e

    -- 1) Точный физический рейкаст через статическую геометрию (стены/здания)
    local okBridge, clear = pcall(function()
        if SmartAimLockBridge and SmartAimLockBridge.HasClearLOS then
            return SmartAimLockBridge.HasClearLOS(player, fx, fy, fz, tx, ty, tz)
        end
        return nil
    end)
    if okBridge and type(clear) == "boolean" then
        return clear
    end

    -- 2) Нативная проверка видимости цели движком (без рейкаста сквозь стены)
    if targetEnt and IsDefined(targetEnt) then
        local okVis, vis = pcall(function()
            local ts = Game.GetTargetingSystem()
            return ts and ts:IsVisibleTarget(player, targetEnt)
        end)
        if okVis and type(vis) == "boolean" then
            return vis
        end
    end
    return false
end

local function rayPerpDist(camPos, camFwd, pt)
    local v = vecSub(pt, camPos)
    local along = vecDot(v, camFwd)
    if along <= 0.5 then return 999.0, along end
    local proj = vecAdd(camPos, vecScale(camFwd, along))
    return vecLen(vecSub(pt, proj)), along
end

local function scanThrowTargetInSet(player, ts, camPos, camFwd, targetingSet, maxConeDeg, maxPerpBase, checkLOS)
    local okScan, bestObj = pcall(function()
        local q = nil
        local okQ, qNpc = pcall(function() return Game.TSQ_NPC() end)
        q = (okQ and qNpc) or TargetSearchQuery.new()
        q.testedSet = targetingSet
        q.maxDistance = 52.0
        q.ignoreInstigator = true

        local parts = getTargetPartsSafe(ts, player, q)
        if not parts then return nil end

        local minCos = math.cos(math.rad(maxConeDeg))
        local checked = {}
        local bestTarget = nil
        local bestPerp = 999.0

        for _, part in ipairs(parts) do
            local comp = part and part:GetComponent() or nil
            local ent = comp and comp:GetEntity() or nil
            if ent and IsDefined(ent) and ent:IsA("NPCPuppet") then
                local h = entityHashKey(ent)
                if h and not checked[h] then
                    checked[h] = true
                    if isValidTarget(ent, false) then
                        local headPos = getTargetHeadPos(ent)
                        if headPos then
                            local chestPos = { x = headPos.x, y = headPos.y, z = headPos.z - 0.42 }
                            local toHead = vecSub(headPos, camPos)
                            local dist = vecLen(toHead)
                            if dist >= 1.0 and dist <= 52.0 then
                                -- Небольшое упреждение выше головы (компенсация падения ножа на дальней дистанции)
                                local dropLead = math.min(0.85, math.max(0.0, (dist - 10.0) * 0.028))
                                local leadPos = { x = headPos.x, y = headPos.y, z = headPos.z + dropLead }

                                local cHead = vecDot(camFwd, vecNorm(toHead))
                                local cChest = vecDot(camFwd, vecNorm(vecSub(chestPos, camPos)))
                                local cLead = vecDot(camFwd, vecNorm(vecSub(leadPos, camPos)))
                                local bestCos = math.max(cHead, math.max(cChest, cLead))

                                local pHead = rayPerpDist(camPos, camFwd, headPos)
                                local pChest = rayPerpDist(camPos, camFwd, chestPos)
                                local pLead = rayPerpDist(camPos, camFwd, leadPos)
                                local perp = math.min(pHead, math.min(pChest, pLead))

                                -- Жёсткий коридор вокруг луча прицела (~0.65..0.95 м): бросок в пустоту/стену НЕ захватит далёкого прохожего!
                                local allowedPerp = maxPerpBase + math.min(0.30, math.max(0.0, (dist - 12.0) * 0.012))

                                if bestCos >= minCos and perp <= allowedPerp and perp < bestPerp then
                                    if (not checkLOS)
                                        or isPositionLineOfSightClear(player, camPos, headPos, ent)
                                        or isPositionLineOfSightClear(player, camPos, chestPos, ent) then
                                        bestPerp = perp
                                        bestTarget = ent
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestTarget
    end)
    if okScan and bestObj then
        return bestObj
    end
    return nil
end

local function findThrowTarget(player, cam, trackedTarget)
    if isValidTarget(trackedTarget, false) then
        return trackedTarget
    end
    local ts = Game.GetTargetingSystem()
    if not ts then return nil end

    local target = ts:GetLookAtObject(player, false, false)
    if isValidTarget(target, false) then return target end

    target = ts:GetLookAtObject(player, true, false)
    if isValidTarget(target, false) then return target end

    if not cam then return nil end
    local mat = cam:GetLocalToWorld()
    local pV = Matrix.GetTranslation(mat)
    local fV = Matrix.GetDirectionVector(mat)
    local camPos = { x = pV.x, y = pV.y, z = pV.z }
    local camFwd = vecNorm({ x = fV.x, y = fV.y, z = fV.z })

    -- Узкий точный конус + строгий коридор по метрам: ловит упреждение и спокойных NPC, но игнорирует броски в пустоту!
    local maxConeDeg = 3.5
    local maxPerpBase = 0.65

    -- 1) Сначала ищем среди видимых боевой системой целей (Visible)
    local found = scanThrowTargetInSet(player, ts, camPos, camFwd, TargetingSet.Visible, maxConeDeg, maxPerpBase, true)
    if found then return found end

    -- 2) Запасной проход по ВСЕМ NPC (Complete) с обязательной проверкой прямой видимости (не сквозь стены!)
    return scanThrowTargetInSet(player, ts, camPos, camFwd, TargetingSet.Complete, maxConeDeg, maxPerpBase, true)
end

local function isTargetDeadOrDefeated(target)
    if not target or not IsDefined(target) then return false end
    local ok, dead = pcall(function()
        if target:IsDead() or ScriptedPuppet.IsDefeated(target) then return true end
        local hp = Game.GetStatPoolsSystem():GetStatPoolValue(target:GetEntityID(), gamedataStatPoolType.Health, false)
        return type(hp) == "number" and hp <= 0.5
    end)
    return ok and dead
end

local function isAttackLethal(target, attackData)
    local lethal = false
    pcall(function()
        if attackData and IsDefined(attackData) then
            if attackData:HasFlag(hitFlag.WasKillingBlow)
                or attackData:HasFlag(hitFlag.Kill)
                or attackData:HasFlag(hitFlag.Defeated) then
                lethal = true
                return
            end
        end
        if isTargetDeadOrDefeated(target) then
            lethal = true
        end
    end)
    return lethal
end

local function recordProjectedHit(hitEvent, srcTag)
    if not hitEvent then return end
    pcall(function()
        local target = hitEvent.target
        if not target or not IsDefined(target) or not target:IsA("NPCPuppet") then return end
        local attackData = hitEvent.attackData
        if not attackData or not IsDefined(attackData) then return end
        local inst = attackData:GetInstigator()
        if not inst or not IsDefined(inst) or not inst:IsPlayer() then return end

        local dmg = hitEvent.attackComputed:GetTotalAttackValue(gamedataStatPoolType.Health)
        local curHp = Game.GetStatPoolsSystem():GetStatPoolValue(target:GetEntityID(), gamedataStatPoolType.Health, false)
        -- КРИТИЧНО: игнорируем dmg <= 0.0 (движок выходит из ProcessProjectionPipeline досрочно при кэш-хите с 0.0,
        -- не даём этому нулю затирать реальный предпросмотр урона!)
        if type(dmg) == "number" and dmg > 0.5 and type(curHp) == "number" and curHp > 0.0 then
            local tKey = entityHashKey(target)
            if tKey then
                local isHs = false
                local isKill = false
                pcall(function()
                    isHs = attackData:HasFlag(hitFlag.Headshot) or attackData:HasFlag(hitFlag.WeakspotHit)
                    isKill = attackData:HasFlag(hitFlag.Kill)
                end)
                projectedDamageByTarget[tKey] = {
                    dmg = dmg,
                    curHp = curHp,
                    willKill = (dmg >= curHp * 0.99) or isKill,
                    isHs = isHs,
                    src = srcTag,
                    time = os.clock(),
                }
            end
        end
    end)
end

local function readLiveNameplateProjection(target)
    if not nameplateDefs or not target or not IsDefined(target) then return nil end
    local ok, dmgVal = pcall(function()
        local bb = Game.GetBlackboardSystem():Get(nameplateDefs)
        if not bb then return nil end
        local bbEnt = bb:GetEntityID(nameplateDefs.EntityID)
        if not bbEnt then return nil end
        if tostring(bbEnt.hash) ~= entityHashKey(target) then return nil end
        local proj = bb:GetInt(nameplateDefs.DamageProjection)
        if type(proj) == "number" and proj > 0 then
            return proj
        end
        return nil
    end)
    if ok and dmgVal then return dmgVal end
    return nil
end

local function passesTargetFilter(target, knownLethal)
    if settings.targetFilter == TARGET_ALL then
        return true
    end

    if settings.targetFilter == TARGET_STRONG then
        local okStrong, strong = pcall(function()
            if target:IsBoss() or target:IsCharacterCyberpsycho() then return true end
            local rarity = target:GetNPCRarity()
            return rarity == gamedataNPCRarity.Elite
                or rarity == gamedataNPCRarity.Officer
                or rarity == gamedataNPCRarity.Boss
                or rarity == gamedataNPCRarity.MaxTac
        end)
        return okStrong and strong
    end

    if settings.targetFilter == TARGET_LETHAL then
        if knownLethal ~= nil then
            return knownLethal
        end

        -- Берём ТОЛЬКО реальный предпросмотр урона самого движка игры (то, что движок рисует на полоске ХП врага):
        -- никаких выдуманных формул и коэффициентов — учитываются все перки, моды, импланты, броня и зона попадания!
        local curHp = nil
        pcall(function()
            curHp = Game.GetStatPoolsSystem():GetStatPoolValue(target:GetEntityID(), gamedataStatPoolType.Health, false)
        end)
        if type(curHp) ~= "number" or curHp <= 0.0 then
            return false
        end

        local now = os.clock()
        local tKey = entityHashKey(target)
        local rec = tKey and projectedDamageByTarget[tKey] or nil
        local bbProj = readLiveNameplateProjection(target)
        local inCombat = false
        pcall(function()
            local pl = Game.GetPlayer()
            inCombat = pl and IsDefined(pl) and pl:IsInCombat() or false
        end)

        -- Берём реальное значение предпросмотра движка: приоритет у свежего FillInDamageBlackboard / ProcessProjectionPipeline,
        -- либо прямое значение полоски ХП из UI_NameplateData.DamageProjection
        local bestDmg = 0.0
        local bestSrc = "NONE"
        local isHsFlag = false
        local hasKillFlag = false

        if rec and (now - rec.time) <= 1.5 and rec.dmg > 0.5 then
            bestDmg = rec.dmg
            bestSrc = rec.src
            isHsFlag = rec.isHs == true
            hasKillFlag = rec.willKill == true
        end
        if bbProj and bbProj > bestDmg then
            bestDmg = bbProj
            bestSrc = bestSrc .. "+BB"
        end

        local lethal = hasKillFlag or (bestDmg >= curHp * 0.99)
        local nearHead = false
        local effDmg = bestDmg

        -- Движковый ProcessProjectionPipeline для метательных ножей считает базовый урон (в тело, с учётом всех перков,
        -- модов и брони врага), но ставит hs=false и не применяет нативный стат HeadshotDamageMultiplier оружия!
        -- Поэтому, если движок ещё не учёл хэдшот (hs=false), а прицел наведён точно в голову (<= 0.24 м),
        -- умножаем реальный движковый projDmg на реальный стат HeadshotDamageMultiplier текущего оружия.
        if (not lethal) and bestDmg > 0.5 and (not isHsFlag) then
            pcall(function()
                local pl = Game.GetPlayer()
                if not pl or not IsDefined(pl) then return end
                local cam = pl:GetFPPCameraComponent()
                local headPos = getTargetHeadPos(target)
                if not cam or not headPos then return end

                local mat = cam:GetLocalToWorld()
                local pV = Matrix.GetTranslation(mat)
                local fV = Matrix.GetDirectionVector(mat)
                local cPos = { x = pV.x, y = pV.y, z = pV.z }
                local cFwd = vecNorm({ x = fV.x, y = fV.y, z = fV.z })
                local distToH = vecLen(vecSub(headPos, cPos))
                local dropLead = math.min(0.45, math.max(0.0, (distToH - 12.0) * 0.018))
                local leadHead = { x = headPos.x, y = headPos.y, z = headPos.z + dropLead }
                local pHead = math.min(rayPerpDist(cPos, cFwd, headPos), rayPerpDist(cPos, cFwd, leadHead))
                if pHead <= 0.24 then
                    nearHead = true
                    local w = ScriptedPuppet.GetActiveWeapon(pl)
                    if w and IsDefined(w) then
                        local hsStat = Game.GetStatsSystem():GetStatValue(w:GetEntityID(), gamedataStatType.HeadshotDamageMultiplier)
                        if type(hsStat) == "number" and hsStat > 0.05 then
                            effDmg = bestDmg * (1.0 + hsStat)
                        end
                    end
                end
            end)
            lethal = (effDmg >= curHp * 0.99)
        end

        return lethal
    end

    return true
end

local function passesHeadshotCheck(cam, headPos)
    if not settings.headshotOnly then return true end
    local mat = cam:GetLocalToWorld()
    local posV = Matrix.GetTranslation(mat)
    local fwdV = Matrix.GetDirectionVector(mat)
    local camPos = { x = posV.x, y = posV.y, z = posV.z }
    local camFwd = vecNorm({ x = fwdV.x, y = fwdV.y, z = fwdV.z })

    local toHead = vecSub(headPos, camPos)
    local dist = vecLen(toHead)
    if dist < 0.5 then return false end

    local dirToHead = vecScale(toHead, 1.0 / dist)
    local cosAngle = vecDot(camFwd, dirToHead)
    if cosAngle >= 0.9954 then return true end
    -- Учитываем поправку на падение ножа (прицел чуть выше головы на дальней дистанции)
    local dropLead = math.min(0.75, math.max(0.0, (dist - 10.0) * 0.025))
    if dropLead > 0.01 then
        local leadHead = { x = headPos.x, y = headPos.y, z = headPos.z + dropLead }
        local dirToLead = vecNorm(vecSub(leadHead, camPos))
        if vecDot(camFwd, dirToLead) >= 0.9954 then return true end
    end
    return false
end

local function beginReturnPhase()
    if state == STATE_RETURN or state == STATE_IDLE then return end
    -- Сразу размораживаем анимацию игрока, снимаем блокировку камеры/AimAssist и возвращаем управление в начале возврата
    setCameraControlLocked(false)
    setPlayerSkeletonFreeze(false)
    state = STATE_RETURN
    returnElapsed = 0.0
    returnStartLocalPos = { x = appliedLocalPos.x, y = appliedLocalPos.y, z = appliedLocalPos.z }
    returnStartLocalRot = { i = appliedLocalRot.i, j = appliedLocalRot.j, k = appliedLocalRot.k, r = appliedLocalRot.r }
    returnStartFOV = fovCurrent
end

local function beginHoldPhase()
    if state ~= STATE_FOLLOW then return end
    state = STATE_HOLD
    holdElapsed = 0.0
    local camPos = currentCamWorldPos or lastProjPos
    local headPos = smoothedHeadPos or getTargetHeadPos(activeTarget)
    -- Инициализируем плавную киношную орбиту (облёт слева-направо или справа-налево) вокруг головы и воткнутого ножа!
    if headPos then
        local targetDist = math.max(0.35, settings.stopDistance)
        local dir = lastVelDir or { x = 0.0, y = 1.0, z = 0.0 }
        local flat = { x = dir.x, y = dir.y, z = 0.0 }
        if vecLen(flat) < 0.05 then flat = { x = 0.0, y = 1.0, z = 0.0 } end
        holdDirFlat = vecNorm(flat)
        holdRightFlat = vecNorm(vecCross(holdDirFlat, { x = 0.0, y = 0.0, z = 1.0 }))

        local baseAngleDeg = (activeShotStyle == STYLE_CLASSIC_CHASE) and 28 or math.min(85, math.max(15, settings.flightSideAngle or 70))
        local holdAngRad = math.rad(baseAngleDeg) * 0.65
        holdStartAzimuth = holdAngRad * sideSign
        holdBaseHeight = (activeShotStyle == 2) and -0.06 or 0.08

        if settings.orbitMode == ORBIT_OFF then
            orbitSweepSign = 0.0
        elseif settings.orbitMode == ORBIT_LEFT_TO_RIGHT then
            orbitSweepSign = 1.0
        elseif settings.orbitMode == ORBIT_RIGHT_TO_LEFT then
            orbitSweepSign = -1.0
        else
            -- Авто: если камера прилетела слева (sideSign < 0), облетаем слева-направо (+1); если справа — справа-налево (-1)
            orbitSweepSign = -sideSign
        end

        local backOffset = vecScale(holdDirFlat, -targetDist * math.cos(holdStartAzimuth))
        local sideOffset = vecScale(holdRightFlat, targetDist * math.sin(holdStartAzimuth))
        camPos = vecAdd(headPos, vecAdd(backOffset, vecAdd(sideOffset, { x = 0.0, y = 0.0, z = holdBaseHeight })))
    end
    holdCamWorldPos = camPos
    setSlowMo(settings.impactSlowdown)
end

local function initCameraScene(cam, startPos, headPos, slowPercent)
    state = STATE_FOLLOW
    flightElapsed = 0.0
    holdElapsed = 0.0
    returnElapsed = 0.0

    -- Направление стороны полёта и облёта
    if settings.orbitMode == ORBIT_LEFT_TO_RIGHT then
        sideSign = -1.0
    elseif settings.orbitMode == ORBIT_RIGHT_TO_LEFT then
        sideSign = 1.0
    else
        sideSign = -sideSign
    end

    -- Выбор ракурса для этого броска
    if settings.flightCameraStyle == STYLE_DYNAMIC_MIX then
        -- 1 = боковой с облётом, 2 = низкий героический, 3 = классический сзади-сбоку
        activeShotStyle = math.random(1, 3)
    else
        activeShotStyle = settings.flightCameraStyle or STYLE_SIDE_ORBIT
    end

    lastProjPos = startPos
    lastVelDir = vecNorm(vecSub(headPos, startPos))
    flightStartDist = math.max(2.0, vecLen(vecSub(headPos, startPos)))
    smoothedHeadPos = { x = headPos.x, y = headPos.y, z = headPos.z }

    local pPos, pRot = getParentCameraTransform(cam)
    currentCamWorldPos = pPos
    currentCamWorldRot = pRot
    appliedLocalPos = { x = 0.0, y = 0.0, z = 0.0 }
    appliedLocalRot = { i = 0.0, j = 0.0, k = 0.0, r = 1.0 }

    -- Сохраняем точный нормальный FOV игрока (и исходный зум, если игрок целился из снайперки)
    fovNormal = getPlayerNormalFOV()
    local okFov, curFov = pcall(function() return cam:GetFOV() end)
    if okFov and type(curFov) == "number" and curFov > 1.0 then
        fovStart = curFov
        fovCurrent = curFov
        fovActive = (curFov < (fovNormal - 1.5)) or ((settings.cinematicZoomDeg or 0) > 0)
        fovElapsed = 0.0
    else
        fovActive = (settings.cinematicZoomDeg or 0) > 0
        fovStart = fovNormal
        fovCurrent = fovNormal
        fovElapsed = 0.0
    end

    setIfpSuspended(true)
    setCameraControlLocked(true)
    setPlayerSkeletonFreeze(true)
    setSlowMo(slowPercent)
end

-- Проверяет, является ли target последним живым враждебным врагом в схватке (в радиусе 30 м)
local function isLastLivingEnemy(player, target)
    if not settings.alwaysOnLastEnemy then return false end
    if not player or not IsDefined(player) or not target or not IsDefined(target) then return false end

    local okCheck, result = pcall(function()
        local isHostileOrCombat = false
        if target:IsInCombat() then
            isHostileOrCombat = true
        elseif GameObject.GetAttitudeBetween(player, target) == EAIAttitude.AIA_Hostile then
            isHostileOrCombat = true
        end
        if not isHostileOrCombat then
            return false
        end

        local targetHash = entityHashKey(target)
        local ts = Game.GetTargetingSystem()
        if not ts then return false end

        local q = nil
        local okQ, qNpc = pcall(function() return Game.TSQ_NPC() end)
        q = (okQ and qNpc) or TargetSearchQuery.new()
        q.testedSet = TargetingSet.Complete
        q.maxDistance = 30.0
        q.ignoreInstigator = true
        local parts = getTargetPartsSafe(ts, player, q)
        if not parts then return false end

        local checked = {}
        for _, part in ipairs(parts) do
            local ent = part:GetComponent() and part:GetComponent():GetEntity() or nil
            if ent and IsDefined(ent) and ent:IsA("NPCPuppet") then
                local h = entityHashKey(ent)
                if h and h ~= targetHash and not checked[h] then
                    checked[h] = true
                    if ScriptedPuppet.IsActive(ent) and not ScriptedPuppet.IsDefeated(ent) then
                        if ent:IsInCombat() or GameObject.GetAttitudeBetween(player, ent) == EAIAttitude.AIA_Hostile then
                            return false
                        end
                    end
                end
            end
        end
        return true
    end)
    return okCheck and result == true
end

local function isGamePausedOrMenu(ts)
    if isOverlayOpen then return true end
    -- ВАЖНО: НЕ проверяем ts:IsPausedState()! В Cyberpunk 2077 IsPausedState() означает лишь
    -- заморозку 24-часовых часов времени суток квестом (например, побег с Сойкой в Phantom Liberty),
    -- а НЕ паузу игры!
    local okPaused, paused = pcall(function()
        local sc = GetSingleton("inkMenuScenario")
        if not sc then return false end
        local h = sc:GetSystemRequestsHandler()
        return h and h:IsGamePaused()
    end)
    if okPaused and paused then return true end

    if uiDefs then
        local bbUI = Game.GetBlackboardSystem():Get(uiDefs)
        if bbUI and bbUI:GetBool(uiDefs.IsInMenu) then
            return true
        end
    end

    if ts and ts:IsTimeDilationActive() and (ts:GetActiveTimeDilation() or 1.0) <= 0.0001 then
        return true
    end

    return false
end

-- Запуск для метательного оружия (реальный летящий нож/топор)
local function tryStartThrowableKillCam(projectile, eventData, trackedTarget)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if not (settings.allWeapons or settings.allowThrowable) then return end
    if isGamePausedOrMenu(Game.GetTimeSystem()) then return end

    local player = Game.GetPlayer()
    if not player or not IsDefined(player) or player:IsDead() then return end

    if not isPlayerProjectile(projectile, eventData, player) then
        return
    end

    -- Каждый бросок с найденной целью оцениваем ровно один раз (защита от двойного ролла OnShootTarget + ExecuteParabolicLaunch)
    local projHash = entityHashKey(projectile)
    local nowClock = os.clock()
    if projHash and projHash == lastEvaluatedProjHash and (nowClock - lastEvaluatedProjTime) < 0.15 then
        return
    end

    local engineAiming = isPlayerEngineAiming(player)
    if settings.holdAimToKeep and not isAimHeld() and not engineAiming then return end

    local cam = player:GetFPPCameraComponent()
    if not cam then return end

    local startPos = nil
    pcall(function()
        if eventData and eventData.startPoint then
            local sp = eventData.startPoint
            if sp.x ~= 0.0 or sp.y ~= 0.0 or sp.z ~= 0.0 then
                startPos = { x = sp.x, y = sp.y, z = sp.z }
            end
        end
    end)
    if not startPos then
        local mat0 = cam:GetLocalToWorld()
        local p0 = Matrix.GetTranslation(mat0)
        startPos = { x = p0.x, y = p0.y, z = p0.z }
    end

    local playerPosRaw = player:GetWorldPosition()
    if not playerPosRaw then return end
    local playerPos = { x = playerPosRaw.x, y = playerPosRaw.y, z = playerPosRaw.z }

    local target = findThrowTarget(player, cam, trackedTarget)
    if not target then return end

    lastEvaluatedProjHash = projHash
    lastEvaluatedProjTime = nowClock

    local headPos = getTargetHeadPos(target)
    if not headPos then return end

    local dist = vecLen(vecSub(headPos, playerPos))
    if dist < settings.minDistance then return end
    if not passesTargetFilter(target, nil) then return end
    if not passesHeadshotCheck(cam, headPos) then return end
    if settings.chancePercent < 100 then
        local forceLast = isLastLivingEnemy(player, target)
        if not forceLast and math.random(1, 100) > settings.chancePercent then return end
    end

    if state == STATE_RETURN then
        stopKillCamImmediately()
    end

    aimFallbackActive = settings.holdAimToKeep and (not isAimHeld()) and engineAiming
    activeProjectile = projectile
    activeTarget = target
    launchStartPos = { x = startPos.x, y = startPos.y, z = startPos.z }
    isVirtualBullet = false
    projHitConfirmed = false
    projHitElapsed = 0.0
    activeTargetKilled = false
    initCameraScene(cam, startPos, headPos, settings.flightSlowdown)
end

-- Запуск по реальному попаданию (проверенному после списания HP)
local function tryStartConfirmedKillCam(target, hitPos, knownLethal)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if isGamePausedOrMenu(Game.GetTimeSystem()) then return end

    local player = Game.GetPlayer()
    if not player or not IsDefined(player) or player:IsDead() then return end

    local engineAiming = isPlayerEngineAiming(player)
    if settings.holdAimToKeep and not isAimHeld() and not engineAiming then return end

    if not isValidTarget(target, true) then return end
    if not passesTargetFilter(target, knownLethal) then return end

    local cam = player:GetFPPCameraComponent()
    if not cam then return end

    local headPos = getTargetHeadPos(target)
    local aimFocus = headPos or hitPos
    if not aimFocus then return end

    local mat = cam:GetLocalToWorld()
    local p0 = Matrix.GetTranslation(mat)
    local startPos = { x = p0.x, y = p0.y, z = p0.z }
    local dist = vecLen(vecSub(aimFocus, startPos))
    if dist < settings.minDistance then return end

    if settings.chancePercent < 100 then
        local forceLast = knownLethal and isLastLivingEnemy(player, target)
        if not forceLast and math.random(1, 100) > settings.chancePercent then return end
    end

    if state == STATE_RETURN then
        stopKillCamImmediately()
    end

    aimFallbackActive = settings.holdAimToKeep and (not isAimHeld()) and engineAiming
    activeProjectile = nil
    activeTarget = target
    isVirtualBullet = true
    virtualStartPos = startPos
    virtualHitPos = hitPos
    virtualEndPos = aimFocus
    -- Виртуальный доезд камеры теперь честно зависит от «Замедления в полёте» (а не зашит в 0.25 с!)
    local slowFactor = 1.0 / math.max(0.08, 1.0 - ((settings.flightSlowdown or 80) / 100.0))
    virtualFlightDuration = math.min(1.60, math.max(0.35, (dist / 65.0) * math.min(4.0, slowFactor * 0.45)))

    initCameraScene(cam, startPos, aimFocus, settings.flightSlowdown)
end

-- Фильтр OnHit: в REDengine ScriptedPuppet.OnHit срабатывает ДО списания HP,
-- поэтому для TARGET_LETHAL мы планируем точную проверку смерти через 0.06 сек!
local function tryStartOnHitKillCam(target, evt)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if isGamePausedOrMenu(Game.GetTimeSystem()) then return end

    local player = Game.GetPlayer()
    if not player or not IsDefined(player) or player:IsDead() then return end

    local engineAiming = isPlayerEngineAiming(player)
    if settings.holdAimToKeep and not isAimHeld() and not engineAiming then return end

    if not isValidTarget(target, true) then return end

    local okData, attackData = pcall(function() return evt.attackData end)
    if not okData or not attackData or not IsDefined(attackData) then return end

    local okInst, isPlayerInst = pcall(function()
        local inst = attackData:GetInstigator()
        return inst and IsDefined(inst) and inst:IsPlayer()
    end)
    if not okInst or not isPlayerInst then return end

    -- Определяем, подходит ли оружие (разрешённый огнестрел ИЛИ брошенный нож/топор)
    local okType, validShot = pcall(function()
        if attackData:HasFlag(hitFlag.QuickHack) or attackData:HasFlag(hitFlag.DealNoDamage) then
            return false
        end
        local atype = attackData:GetAttackType()
        if atype == gamedataAttackType.Effect then
            return false
        end
        local weapon = attackData:GetWeapon()
        if not weapon or not IsDefined(weapon) then return false end
        -- Для метательного оружия Kill-Cam запускается ТОЛЬКО в момент броска с реальным полётом снаряда,
        -- чтобы никогда не было запоздалого приближения «только в момент попадания»!
        if weapon:IsThrowable() then
            return false
        end
        if AttackData.IsMelee(atype) then return false end
        if not anyRangedEnabled() then return false end
        local rec = TweakDBInterface.GetWeaponItemRecord(ItemID.GetTDBID(weapon:GetItemID()))
        if not rec then return false end
        return isRangedWeaponAllowed(rec:ItemType():Type())
    end)
    if not okType or not validShot then return end

    if settings.headshotOnly then
        local okHead, isHeadOrCrit = pcall(function()
            return attackData:HasFlag(hitFlag.Headshot)
                or attackData:HasFlag(hitFlag.WeakspotHit)
                or attackData:HasFlag(hitFlag.CriticalHit)
        end)
        if not okHead or not isHeadOrCrit then return end
    end

    local hitPos = nil
    pcall(function()
        if evt and evt.hitPosition then
            local hp = evt.hitPosition
            if hp.x ~= 0.0 or hp.y ~= 0.0 or hp.z ~= 0.0 then
                hitPos = { x = hp.x, y = hp.y, z = hp.z }
            end
        end
    end)

    local knownLethal = isAttackLethal(target, attackData)
    if knownLethal or settings.targetFilter ~= TARGET_LETHAL then
        tryStartConfirmedKillCam(target, hitPos, knownLethal)
        return
    end

    -- OnHit произошёл ДО списания HP — проверяем реальную смерть через 0.06 сек!
    table.insert(pendingOnHitChecks, {
        due = os.clock() + 0.06,
        target = target,
        hitPos = hitPos,
    })
end

-- ---------- Меню настроек RU / EN (Native Settings UI) ----------

local function setupMenu()
    local nativeSettings = GetMod("nativeSettings")
    if not nativeSettings then return end

    if not nativeSettings.pathExists("/KnifeKillCam") then
        nativeSettings.addTab("/KnifeKillCam", L("Камера броска", "Knife Kill-Cam"))
    end

    if nativeSettings.pathExists("/KnifeKillCam/main") then
        nativeSettings.removeSubcategory("/KnifeKillCam/main")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/main", L("Условия срабатывания", "Trigger Conditions"))

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        L("Включить Kill-Cam", "Enable Kill-Cam"),
        L(
            "Камера летит за снарядом к врагу, останавливается рядом с головой и показывает попадание крупным планом.",
            "Follows your thrown knife/axe in slow-motion and orbits the impact in cinematic close-up."
        ),
        settings.enabled, defaults.enabled,
        function(v)
            settings.enabled = v
            saveSettings()
            if not v then stopKillCamImmediately() end
        end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        L("Показывать, пока удерживается прицел", "Hold Aim to Keep Active"),
        L(
            "Если включено, эффект длится только пока вы держите кнопку прицеливания (L2 / ПКМ). Отпустите прицел в любой момент — камера сразу вернётся к глазам.",
            "When enabled, Kill-Cam stays active only while you hold Aim (RMB / L2). Release Aim at any moment to snap back to V's eyes."
        ),
        settings.holdAimToKeep, defaults.holdAimToKeep,
        function(v) settings.holdAimToKeep = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        L("Любые поражаемые NPC (не только враги)", "Any Damageable NPC (Not Only Hostiles)"),
        L(
            "Если включено, камера срабатывает на любых NPC, которым можно нанести урон (прохожие, полиция, нейтралы), исключая союзников, детей и неуязвимых.",
            "When enabled, triggers on any damageable NPC (street gangs, police, neutrals), excluding allies, children, and invulnerable characters."
        ),
        settings.allowAnyDamageableNPC, defaults.allowAnyDamageableNPC,
        function(v) settings.allowAnyDamageableNPC = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        L("Всегда на последнем враге в бою", "Always Trigger on Last Enemy"),
        L(
            "Если включено, последний живой враг в перестрелке (в радиусе 30 м) гарантированно получает киношный Kill-Cam, даже если общий «Шанс срабатывания» снижен (например, до 25–30%).",
            "Guarantees a cinematic Kill-Cam on the last living enemy in combat (within 30 m), even if Trigger Chance is lowered (e.g. 25–30%)."
        ),
        settings.alwaysOnLastEnemy, defaults.alwaysOnLastEnemy,
        function(v) settings.alwaysOnLastEnemy = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/main",
        L("Шанс срабатывания (%)", "Trigger Chance (%)"),
        L(
            "Вероятность включения камеры при подходящем броске/выстреле (100% — всегда, 30–50% — для редких киношных моментов).",
            "Probability to trigger Kill-Cam on a qualifying throw/shot (100% = always, 30–50% = occasional cinematic moments)."
        ),
        0, 100, 5,
        settings.chancePercent, defaults.chancePercent,
        function(v) settings.chancePercent = v; saveSettings() end
    )

    nativeSettings.addSelectorString(
        "/KnifeKillCam/main",
        L("Какие враги подходят", "Target Filter"),
        L(
            "Фильтр целей: все враги, только сильные (элита, 2+ полоски, боссы) или только смертельный выстрел/бросок.",
            "Choose which targets trigger Kill-Cam: All enemies, Strong only (elites/bosses), or Lethal throws/shots only (uses engine damage preview)."
        ),
        {
            [1] = L("Все враги", "All Enemies"),
            [2] = L("Сильные враги (элита / боссы)", "Strong Enemies (Elite / Bosses)"),
            [3] = L("Только смертельное попадание", "Lethal Hits Only"),
        },
        settings.targetFilter, defaults.targetFilter,
        function(v) settings.targetFilter = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        L("Только хэдшот / крит", "Headshots / Crits Only"),
        L(
            "Срабатывает только при попадании в голову или критическом ударе.",
            "Triggers only on headshots or critical hits."
        ),
        settings.headshotOnly, defaults.headshotOnly,
        function(v) settings.headshotOnly = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/main",
        L("Мин. дистанция (м)", "Min Distance (m)"),
        L(
            "Ближе этой дистанции камера не включается, чтобы не дёргаться в ближнем бою.",
            "Kill-Cam will not trigger closer than this distance to keep close-quarters combat snappy."
        ),
        3, 40, 1,
        settings.minDistance, defaults.minDistance,
        function(v) settings.minDistance = v; saveSettings() end
    )

    if nativeSettings.pathExists("/KnifeKillCam/weapons") then
        nativeSettings.removeSubcategory("/KnifeKillCam/weapons")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/weapons", L("Типы оружия", "Weapon Types"))

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Применять ко ВСЕМ видам оружия", "Enable for ALL Weapons"),
        L(
            "Включает Kill-Cam для любого метательного и огнестрельного оружия сразу (игнорируя галочки ниже).",
            "Enables Kill-Cam for all throwables and firearms at once (overrides individual toggles below)."
        ),
        settings.allWeapons, defaults.allWeapons,
        function(v) settings.allWeapons = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Метательное (ножи, топоры)", "Throwables (Knives, Axes)"),
        L(
            "Камера летит за реальным физическим ножом или топором.",
            "Camera follows the actual physical flying knife or axe."
        ),
        settings.allowThrowable, defaults.allowThrowable,
        function(v) settings.allowThrowable = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Пистолеты и револьверы", "Pistols & Revolvers"),
        L(
            "Камера летит к месту попадания при выстреле из пистолета или револьвера.",
            "Triggers cinematic bullet cam for pistols and revolvers."
        ),
        settings.allowPistols, defaults.allowPistols,
        function(v) settings.allowPistols = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Снайперские и точные винтовки", "Sniper & Precision Rifles"),
        L(
            "Камера летит к месту попадания при выстреле из снайперской или точной винтовки.",
            "Triggers cinematic bullet cam for sniper and precision rifles."
        ),
        settings.allowSnipers, defaults.allowSnipers,
        function(v) settings.allowSnipers = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Штурмовые винтовки", "Assault Rifles"),
        L(
            "Камера летит к месту попадания при выстреле из штурмовой винтовки.",
            "Triggers cinematic bullet cam for assault rifles."
        ),
        settings.allowRifles, defaults.allowRifles,
        function(v) settings.allowRifles = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("Дробовики", "Shotguns"),
        L(
            "Камера летит к месту попадания при выстреле из дробовика.",
            "Triggers cinematic bullet cam for shotguns."
        ),
        settings.allowShotguns, defaults.allowShotguns,
        function(v) settings.allowShotguns = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        L("ПП и пулемёты", "SMGs & LMGs"),
        L(
            "Камера летит к месту попадания при выстреле из пистолета-пулемёта или пулемёта.",
            "Triggers cinematic bullet cam for submachine guns and light/heavy machine guns."
        ),
        settings.allowSMG, defaults.allowSMG,
        function(v) settings.allowSMG = v; saveSettings() end
    )

    if nativeSettings.pathExists("/KnifeKillCam/camera") then
        nativeSettings.removeSubcategory("/KnifeKillCam/camera")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/camera", L("Камера и замедление", "Camera & Slow-Mo"))

    nativeSettings.addRangeFloat(
        "/KnifeKillCam/camera",
        L("Остановка перед врагом (м)", "Close-Up Stop Distance (m)"),
        L(
            "Реальная дистанция крупного плана до головы врага (0.3–0.6 м — очень крупно, 1.0 м — средний план).",
            "Distance from the target's head during the impact close-up (0.3–0.6 m = tight close-up, 1.0 m = medium shot)."
        ),
        0.3, 3.0, 0.1, "%.1f",
        settings.stopDistance, defaults.stopDistance,
        function(v) settings.stopDistance = v; saveSettings() end
    )

    nativeSettings.addRangeFloat(
        "/KnifeKillCam/camera",
        L("Показ попадания (сек)", "Impact Hold Duration (sec)"),
        L(
            "Максимальное время удержания крупного плана головы врага после попадания.",
            "Maximum duration to hold and orbit the impact close-up."
        ),
        0.5, 4.0, 0.1, "%.1f",
        settings.holdDuration, defaults.holdDuration,
        function(v) settings.holdDuration = v; saveSettings() end
    )

    nativeSettings.addSelectorString(
        "/KnifeKillCam/camera",
        L("Стиль съёмки полёта", "Flight Camera Style"),
        L(
            "Выберите киношный стиль камеры в полёте: Боковой с облётом (нож крупно в центре), Динамический микс (случайно чередует боковой, низкий героический и классику) или Классический сзади-сбоку.",
            "Choose flight framing: Cinematic Side Orbit (knife centered in profile), Dynamic Mix (randomly alternates side, low heroic, and classic), or Classic Rear-Side Chase."
        ),
        {
            [1] = L("Боковой киношный (облёт ножа)", "Cinematic Side (Knife Orbit)"),
            [2] = L("Динамический микс (3 ракурса)", "Dynamic Mix (3 Angles)"),
            [3] = L("Классический (сзади-сбоку)", "Classic (Rear-Side Chase)"),
        },
        settings.flightCameraStyle, defaults.flightCameraStyle,
        function(v) settings.flightCameraStyle = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Угол камеры сбоку в полёте (°)", "Flight Side Angle (°)"),
        L(
            "Ракурс камеры относительно полёта ножа: 45–70° = сбоку и слегка сзади — нож чётко виден в центре кадра, а враг впереди; 90° = строго сбоку; 20–30° = классический вид сзади.",
            "Camera angle relative to flight axis: 45–70° = side-rear cinematic view showing the spinning knife clearly; 90° = pure side profile; 20–30° = rear chase."
        ),
        15, 90, 5,
        settings.flightSideAngle, defaults.flightSideAngle,
        function(v) settings.flightSideAngle = v; saveSettings() end
    )

    nativeSettings.addRangeFloat(
        "/KnifeKillCam/camera",
        L("Дистанция камеры от ножа (м)", "Camera Distance from Knife (m)"),
        L(
            "Насколько близко камера летит к самому ножу (по умолчанию: 0.55 м — нож крупно и чётко в центре кадра).",
            "How close the camera tracks the flying knife (default: 0.55 m — crisp close-up centered on the blade)."
        ),
        0.35, 1.20, 0.05, "%.2f",
        settings.flightCamDistance, defaults.flightCamDistance,
        function(v) settings.flightCamDistance = v; saveSettings() end
    )

    nativeSettings.addSelectorString(
        "/KnifeKillCam/camera",
        L("Облёт камеры (орбита)", "Orbital Camera Sweep"),
        L(
            "Плавный киношный облёт камеры по дуге вокруг ножа и цели при попадании (в духе Матрицы / Sniper Elite).",
            "Smooth Matrix / Sniper Elite style orbital arc around the target on impact."
        ),
        {
            [1] = L("Авто (чередовать слева/справа)", "Auto (Alternate Left/Right)"),
            [2] = L("Всегда слева направо", "Always Left-to-Right"),
            [3] = L("Всегда справа налево", "Always Right-to-Left"),
            [4] = L("Без облёта (статично)", "No Orbit (Static)"),
        },
        settings.orbitMode, defaults.orbitMode,
        function(v) settings.orbitMode = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Угол облёта вокруг цели (°)", "Impact Orbit Arc (°)"),
        L(
            "На сколько градусов камера плавно облетает голову врага и воткнутый нож во время крупного плана (по умолчанию: 120°).",
            "Total degrees the camera smoothly orbits around the target and embedded knife during impact close-up (default: 120°)."
        ),
        0, 120, 5,
        settings.orbitDegrees, defaults.orbitDegrees,
        function(v) settings.orbitDegrees = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Киношный зум объектива (°)", "Cinematic Lens Zoom (°)"),
        L(
            "Плавное сужение угла обзора (телеобъектив) во время полёта и попадания — делает нож и крупный план более выразительными (при возврате FOV точно восстанавливается). По умолчанию: 12° (0 — выкл).",
            "Smooth telephoto FOV tightening during flight and impact for dramatic framing (exact native FOV is restored on return). Default: 12° (0 = off)."
        ),
        0, 25, 1,
        settings.cinematicZoomDeg, defaults.cinematicZoomDeg,
        function(v) settings.cinematicZoomDeg = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Киношный наклон горизонта (°)", "Dutch Horizon Tilt (°)"),
        L(
            "Лёгкий динамичный крен камеры («голландский угол») в сторону облёта в духе экшен-фильмов (по умолчанию: 6°, 0 — строго ровный горизонт).",
            "Subtle action-movie camera roll into the orbital sweep (default: 6°, 0 = level horizon)."
        ),
        0, 15, 1,
        settings.dutchTiltDeg, defaults.dutchTiltDeg,
        function(v) settings.dutchTiltDeg = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/camera",
        L("Импульс отдачи камеры при попадании", "Impact Camera Punch"),
        L(
            "Короткий сочный киношный толчок камеры в момент вонзания ножа (0.18 с, без последующего дрожания).",
            "Short damped camera impulse on impact (0.18 s, no lingering shake)."
        ),
        settings.impactPunch, defaults.impactPunch,
        function(v) settings.impactPunch = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Замедление в полёте (%)", "Flight Slow-Mo (%)"),
        L(
            "Степень замедления времени, пока нож летит к цели. Нож летит очень быстро (~40–50 м/с), поэтому для зрелищного полёта рекомендуется 90–96% (до 98% — супер-слоумо).",
            "Time slowdown while the knife flies toward the target. Thrown knives move very fast (~40–50 m/s), so 90–96% is recommended (up to 98% ultra slow-mo)."
        ),
        0, 98, 1,
        settings.flightSlowdown, defaults.flightSlowdown,
        function(v) settings.flightSlowdown = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Замедление при попадании (%)", "Impact Slow-Mo (%)"),
        L(
            "Степень замедления времени во время крупного плана и облёта цели (рекомендуется 80–95%).",
            "Time slowdown during the impact close-up and orbital sweep (recommended: 80–95%)."
        ),
        0, 98, 1,
        settings.impactSlowdown, defaults.impactSlowdown,
        function(v) settings.impactSlowdown = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Скорость возврата к глазам (мс)", "Return Speed to Eyes (ms)"),
        L(
            "За сколько миллисекунд камера резко возвращается обратно к Ви.",
            "Milliseconds for the camera to snap back to V's eyes."
        ),
        100, 1000, 50,
        settings.returnMs, defaults.returnMs,
        function(v) settings.returnMs = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        L("Выход из зума прицела (мс)", "Scope Zoom Restore (ms)"),
        L(
            "При стрельбе из прицела (например, снайперки) за сколько мс угол обзора (FOV) плавно расширяется до обычного.",
            "Milliseconds to smoothly restore FOV when firing from a zoomed scope (e.g. sniper rifle)."
        ),
        0, 2000, 50,
        settings.fovRestoreMs, defaults.fovRestoreMs,
        function(v) settings.fovRestoreMs = v; saveSettings() end
    )
end

-- ---------- События CET ----------

registerForEvent("onInit", function()
    REASON = CName.new("KnifeKillCam")
    NO_CAMERA_CONTROL_ID = TweakDBID.new("GameplayRestriction.NoCameraControl")
    local allDefs = Game.GetAllBlackboardDefs()
    uiDefs = allDefs.UI_System
    nameplateDefs = allDefs.UI_NameplateData
    math.randomseed(os.time())

    cetVersionNum = tonumber((GetVersion():gsub('^v(%d+)%.(%d+)%.(%d+)(.*)', function(major, minor, patch, wip)
        return ('%d.%02d%02d%d'):format(major, minor, patch, (wip == '' and 0 or 1))
    end))) or 1.39

    isRu = detectRussianUI()
    loadSettings()
    saveSettings()
    setupMenu()

    -- Блокируем геймпадный Aim Assist (магнитизм/доводку), чтобы во время Kill-Cam движок не дёргал поворот Ви при ударе
    Override("PlayerPuppet", "ApplyAimAssistSettings", function(this, config, wrapped)
        if config ~= AimAssistSettingConfig.Off and config ~= AimAssistSettingConfig.Count then
            lastAimAssistConfig = config
        end
        if isCameraControlLocked then
            wrapped(AimAssistSettingConfig.Off)
            return
        end
        wrapped(config)
    end)

    Observe("PlayerPuppet", "OnGameAttached", function(player)
        registerPlayerInputListeners(player)
        aimHeldByAction.CameraAim = false
        aimHeldByAction.MeleeBlock = false
        aimFallbackActive = false
        pcall(function()
            local tsInit = Game.GetTimeSystem()
            if tsInit and REASON then
                if tsInit:IsTimeDilationActive(REASON) then
                    tsInit:UnsetTimeDilation(REASON)
                end
                tsInit:UnsetTimeDilationOnLocalPlayerZero(REASON)
            end
            if player and IsDefined(player) and NO_CAMERA_CONTROL_ID then
                Game.GetStatusEffectSystem():RemoveStatusEffect(player:GetEntityID(), NO_CAMERA_CONTROL_ID)
            end
        end)
    end)

    -- Для Reload All Mods внутри уже загруженной игры
    local pInit = Game.GetPlayer()
    registerPlayerInputListeners(pInit)
    -- Если от предыдущего теста остался завышенный FOV, slow-mo или NoCameraControl, сразу очищаем
    pcall(function()
        local tsInit = Game.GetTimeSystem()
        if tsInit and REASON then
            if tsInit:IsTimeDilationActive(REASON) then
                tsInit:UnsetTimeDilation(REASON)
            end
            tsInit:UnsetTimeDilationOnLocalPlayerZero(REASON)
        end
        if pInit and IsDefined(pInit) then
            if NO_CAMERA_CONTROL_ID then
                Game.GetStatusEffectSystem():RemoveStatusEffect(pInit:GetEntityID(), NO_CAMERA_CONTROL_ID)
            end
            local c = pInit:GetFPPCameraComponent()
            if c then
                local norm = getPlayerNormalFOV()
                if c:GetFOV() > norm + 2.0 then
                    c:SetFOV(norm)
                end
            end
        end
    end)

    -- Отслеживаем удержание прицела и блокируем ввод камеры во время FOLLOW и HOLD
    Observe("PlayerPuppet", "OnAction", function(first, second, third)
        local action = cetVersionNum >= 1.14 and second or first
        local consumer = cetVersionNum >= 1.14 and third or second
        if not action then return end

        local listenerAction = GetSingleton("gameinputScriptListenerAction")
        if not listenerAction then return end

        local ok, actionName, actionType, actionValue = pcall(function()
            return Game.NameToString(listenerAction:GetName(action)),
                listenerAction:GetType(action),
                listenerAction:GetValue(action)
        end)
        if not ok or not actionName then return end

        if aimActions[actionName] then
            if actionType == gameinputActionType.BUTTON_PRESSED
                or actionType == gameinputActionType.BUTTON_HOLD_COMPLETE then
                aimHeldByAction[actionName] = true
                aimFallbackActive = false
            elseif actionType == gameinputActionType.BUTTON_RELEASED then
                aimHeldByAction[actionName] = false
                aimFallbackActive = false
                if settings.holdAimToKeep and not isAimHeld() and (state == STATE_FOLLOW or state == STATE_HOLD) then
                    beginReturnPhase()
                end
            elseif actionType == gameinputActionType.AXIS_CHANGE then
                if actionValue > 0.25 then
                    aimHeldByAction[actionName] = true
                    aimFallbackActive = false
                elseif actionValue <= 0.15 then
                    aimHeldByAction[actionName] = false
                    aimFallbackActive = false
                    if settings.holdAimToKeep and not isAimHeld() and (state == STATE_FOLLOW or state == STATE_HOLD) then
                        beginReturnPhase()
                    end
                end
            end
            return
        end

        -- Блокируем повороты мышью и правым стиком ТОЛЬКО во время FOLLOW и HOLD.
        -- Как только начинается RETURN, управление камерой возвращается мгновенно!
        if (state == STATE_FOLLOW or state == STATE_HOLD) and cameraLockActions[actionName] and consumer then
            local consumed = pcall(function() consumer:ConsumeSingleAction() end)
            if not consumed then
                pcall(function() consumer:Consume() end)
            end
        end
    end)

    Observe("MeleeProjectile", "OnProjectileInitialize", function(this, eventData)
        pcall(function()
            if eventData and eventData.owner and eventData.owner:IsPlayer() then
                local now = os.clock()
                local h = entityHashKey(this)
                if h then
                    playerProjHashes[h] = now
                    for k, tsVal in pairs(playerProjHashes) do
                        if (now - tsVal) > 20.0 then
                            playerProjHashes[k] = nil
                        end
                    end
                end
            end
        end)
    end)

    ObserveAfter("MeleeProjectile", "OnShootTarget", function(this, eventData)
        local trackedTarget = nil
        pcall(function()
            local comp = eventData.params.trackedTargetComponent
            if comp then
                trackedTarget = comp:GetEntity()
            end
        end)
        tryStartThrowableKillCam(this, eventData, trackedTarget)
    end)

    ObserveAfter("MeleeProjectile", "OnShoot", function(this, eventData)
        tryStartThrowableKillCam(this, eventData, nil)
    end)

    -- Дополнительная страховка: срабатывает при любом параболическом запуске (включая кастомные стили метания)
    ObserveAfter("MeleeProjectile", "ExecuteParabolicLaunch", function(this, eventData)
        tryStartThrowableKillCam(this, eventData, nil)
    end)

    -- Отслеживаем реальный движковый предпросмотр урона (то, что игра считает для полоски ХП при прицеливании!):
    -- ProcessProjectionPipeline и FillInDamageBlackboard работают прямо в нативном конвейере предпросмотра урона.
    ObserveAfter("DamageSystem", "ProcessProjectionPipeline", function(this, hitEvent, cache)
        if not settings.enabled or settings.targetFilter ~= TARGET_LETHAL then return end
        recordProjectedHit(hitEvent, "ProjectionPipeline")
    end)

    ObserveAfter("DamageSystem", "FillInDamageBlackboard", function(this, hitEvent)
        if not settings.enabled or settings.targetFilter ~= TARGET_LETHAL then return end
        recordProjectedHit(hitEvent, "FillInBlackboard")
    end)

    ObserveAfter("DamageSystem", "ModifyHitData", function(this, hitEvent)
        if not settings.enabled or settings.targetFilter ~= TARGET_LETHAL then return end
        pcall(function()
            if hitEvent and hitEvent.projectionPipeline then
                recordProjectedHit(hitEvent, "ModifyHitProj")
            end
        end)
    end)

    Observe("MeleeProjectile", "OnCollision", function(this, eventData)
        if (state ~= STATE_FOLLOW and state ~= STATE_HOLD) or isVirtualBullet or not activeProjectile then return end
        local okSame, same = pcall(function()
            return this:GetEntityID().hash == activeProjectile:GetEntityID().hash
        end)
        if not okSame or not same then return end

        local hitEnemy = false
        pcall(function()
            if eventData and eventData.hitInstances and #eventData.hitInstances > 0 then
                local hitObj = eventData.hitInstances[1].hitObject
                if hitObj and IsDefined(hitObj) and hitObj:IsA("NPCPuppet") then
                    hitEnemy = true
                    activeTarget = hitObj
                end
            end
        end)

        if hitEnemy then
            projHitConfirmed = true
            projHitElapsed = 0.0
            if state == STATE_FOLLOW then
                beginHoldPhase()
            end
        else
            -- Промах (удар в стену/землю) — сразу возвращаем камеру!
            beginReturnPhase()
        end
    end)

    -- ObserveAfter гарантирует, что урон и смерть цели уже рассчитаны движком:
    -- 1) Подтверждает реальную смертельность активного броска ножа (чтобы не зависать на живом враге при TARGET_LETHAL!)
    -- 2) Запускает Kill-Cam для огнестрела и как страховка для смертельного броска ножа без предпрогноза!
    ObserveAfter("ScriptedPuppet", "OnHit", function(this, evt)
        if not settings.enabled then return end

        -- Если камера уже летит за ножом / держит крупный план — сверяем реальный исход удара!
        if (state == STATE_FOLLOW or state == STATE_HOLD) and not isVirtualBullet and activeTarget and IsDefined(activeTarget) then
            local okSame, same = pcall(function()
                return this and IsDefined(this) and this:GetEntityID().hash == activeTarget:GetEntityID().hash
            end)
            if okSame and same then
                local atk = nil
                pcall(function() atk = evt.attackData end)
                local okPlayerAtk, isPl = pcall(function()
                    return atk and IsDefined(atk) and atk:GetInstigator() and atk:GetInstigator():IsPlayer()
                end)
                if okPlayerAtk and isPl then
                    projHitConfirmed = true
                    projHitElapsed = 0.0
                    if isAttackLethal(this, atk) then
                        activeTargetKilled = true
                    end
                end
            end
            return
        end

        if (state == STATE_IDLE or state == STATE_RETURN) then
            tryStartOnHitKillCam(this, evt)
        end
    end)

    print(MOD_NAME .. ": initialized")
end)

registerHotkey("knife_killcam_cancel", "Прервать Kill-Cam", function()
    if state ~= STATE_IDLE then
        beginReturnPhase()
    end
end)

registerForEvent("onOverlayOpen", function()
    isOverlayOpen = true
end)

registerForEvent("onOverlayClose", function()
    isOverlayOpen = false
end)

registerForEvent("onShutdown", function()
    stopKillCamImmediately()
end)

registerForEvent("onUpdate", function(delta)
    -- Проверяем отложенные OnHit-проверки реальной смерти (т.к. OnHit срабатывает до вычитания HP!)
    if #pendingOnHitChecks > 0 then
        local now = os.clock()
        for i = #pendingOnHitChecks, 1, -1 do
            local item = pendingOnHitChecks[i]
            if now >= item.due then
                table.remove(pendingOnHitChecks, i)
                if item.target and IsDefined(item.target) and isTargetDeadOrDefeated(item.target) then
                    tryStartConfirmedKillCam(item.target, item.hitPos, true)
                end
            end
        end
    end

    -- Если выбран режим «Только смертельное попадание», просим движок рассчитывать предпросмотр урона
    -- при прицеливании даже в открытом бою (а не только в стелсе)!
    if settings.enabled and settings.targetFilter == TARGET_LETHAL and not isOverlayOpen then
        local pProj = Game.GetPlayer()
        if pProj and IsDefined(pProj) and not pProj:IsDead() then
            local aimingNow = isAimHeld() or isPlayerEngineAiming(pProj)
            if aimingNow then
                pcall(function()
                    local w = ScriptedPuppet.GetActiveWeapon(pProj)
                    local atk = w and IsDefined(w) and w:GetCurrentAttack() or nil
                    if atk and IsDefined(atk) then
                        atk:SetDamageProjectionActive(true)
                        forcedProjAttack = atk
                    end
                end)
            elseif forcedProjAttack then
                pcall(function()
                    if IsDefined(forcedProjAttack) then
                        forcedProjAttack:SetDamageProjectionActive(false)
                    end
                end)
                forcedProjAttack = nil
            end
        end
    elseif forcedProjAttack then
        pcall(function()
            if IsDefined(forcedProjAttack) then
                forcedProjAttack:SetDamageProjectionActive(false)
            end
        end)
        forcedProjAttack = nil
    end

    local ts = Game.GetTimeSystem()
    if state == STATE_IDLE then
        -- Страховка: если по какой-то причине в STATE_IDLE осталось активное замедление KnifeKillCam — немедленно снимаем!
        if ts and REASON and ts:IsTimeDilationActive(REASON) then
            ts:UnsetTimeDilation(REASON)
            ts:UnsetTimeDilationOnLocalPlayerZero(REASON)
            isDilationApplied = false
            isPlayerFrozen = false
            lastDilation = 1.0
        end
        return
    end

    if isGamePausedOrMenu(ts) then return end

    local player = Game.GetPlayer()
    if not player or not IsDefined(player) or player:IsDead() then
        stopKillCamImmediately()
        return
    end

    local cam = player:GetFPPCameraComponent()
    if not cam then
        stopKillCamImmediately()
        return
    end

    local dt = math.min(math.max(tonumber(delta) or 0.0, 0.0), 0.1)

    -- Во время FOLLOW и HOLD подавляем геймпадный AimSnap / LookAt / остаточный ввод стика
    -- и страхуем замедление, чтобы сторонний UnsetTimeDilation не сбросил slow-mo во время полёта!
    if state == STATE_FOLLOW or state == STATE_HOLD then
        breakGamepadTargeting(player, cam)
        if isDilationApplied and ts and REASON and not ts:IsTimeDilationActive(REASON) then
            ts:SetTimeDilation(REASON, lastDilation)
        end
    end

    -- Плавное управление FOV: выход из снайперского зума + киношный телеобъектив в полёте и при попадании
    if fovActive and (state == STATE_FOLLOW or state == STATE_HOLD) then
        fovElapsed = fovElapsed + dt
        local zoomDeg = math.max(0, settings.cinematicZoomDeg or 0)
        local targetFov = fovNormal
        if state == STATE_FOLLOW then
            targetFov = math.max(42.0, fovNormal - zoomDeg * 0.55)
        elseif state == STATE_HOLD then
            targetFov = math.max(40.0, fovNormal - zoomDeg)
        end
        if fovStart < (fovNormal - 1.5) and fovElapsed < (settings.fovRestoreMs / 1000.0) then
            local durFov = math.max(0.05, settings.fovRestoreMs / 1000.0)
            local tf = math.min(1.0, fovElapsed / durFov)
            local easedFov = tf * tf * (3.0 - 2.0 * tf)
            fovCurrent = fovStart + (targetFov - fovStart) * easedFov
        else
            fovCurrent = fovCurrent + (targetFov - fovCurrent) * math.min(1.0, dt * 4.5)
        end
        cam:SetFOV(fovCurrent)
    end

    if state == STATE_FOLLOW then
        if settings.holdAimToKeep and not isAimHeld() and not (aimFallbackActive and isPlayerEngineAiming(player)) then
            beginReturnPhase()
            return
        end

        flightElapsed = flightElapsed + dt
        local projPos = nil

        if isVirtualBullet then
            local headNow = getTargetHeadPos(activeTarget)
            if headNow then virtualEndPos = headNow end
            local frac = math.min(1.0, flightElapsed / math.max(0.05, virtualFlightDuration))
            projPos = vecLerp(virtualStartPos, virtualEndPos, frac)
            lastVelDir = vecNorm(vecSub(virtualEndPos, virtualStartPos))
            lastProjPos = projPos
            if frac >= 1.0 then
                beginHoldPhase()
                return
            end
        else
            if flightElapsed > 2.5 or not activeProjectile or not IsDefined(activeProjectile) then
                beginReturnPhase()
                return
            end
            local pRaw = activeProjectile:GetWorldPosition()
            if not pRaw then
                beginReturnPhase()
                return
            end
            projPos = { x = pRaw.x, y = pRaw.y, z = pRaw.z }
            -- Защита от нулевых или «старых» координат пула в первые ~0.06 с до первого физического тика снаряда!
            if (projPos.x == 0.0 and projPos.y == 0.0 and projPos.z == 0.0)
                or (flightElapsed < 0.06 and vecLen(vecSub(projPos, lastProjPos)) > 3.5) then
                projPos = lastProjPos
            end
            local move = vecSub(projPos, lastProjPos)
            local moveLen = vecLen(move)
            if moveLen > 0.02 then
                local moveDir = vecScale(move, 1.0 / moveLen)
                -- Обновляем вектор направления только если нож всё ещё летит вперёд (игнорируем отскок/рывок при ударе)
                if vecDot(moveDir, lastVelDir) > 0.7 then
                    lastVelDir = vecNorm(vecLerp(lastVelDir, moveDir, 0.25))
                end
            end
            lastProjPos = projPos
        end

        local rawHeadPos = getTargetHeadPos(activeTarget)
        if rawHeadPos then
            if smoothedHeadPos then
                smoothedHeadPos = vecLerp(smoothedHeadPos, rawHeadPos, math.min(1.0, dt * 8.0))
            else
                smoothedHeadPos = rawHeadPos
            end
        end
        local headPos = smoothedHeadPos

        if headPos and (isVirtualBullet or flightElapsed >= 0.04) then
            local distToHead = vecLen(vecSub(headPos, projPos))
            if distToHead <= settings.stopDistance then
                beginHoldPhase()
                return
            end
        end

        local right = vecNorm(vecCross(lastVelDir, { x = 0.0, y = 0.0, z = 1.0 }))
        local camDist = math.max(0.35, settings.flightCamDistance or 0.55)
        local baseSideDeg = math.min(90, math.max(15, settings.flightSideAngle or 70))
        local heightOff = 0.05

        if activeShotStyle == STYLE_CLASSIC_CHASE then
            baseSideDeg = 25
            camDist = math.max(camDist, 0.65)
            heightOff = 0.12
        elseif activeShotStyle == 2 then
            -- Низкий героический ракурс снизу-сбоку
            baseSideDeg = math.min(82, math.max(55, baseSideDeg))
            heightOff = -0.14
        end

        -- Доля пройденного пути (0 -> 1) для плавного киношного облёта вокруг ножа прямо во время полёта!
        local flightFrac = 0.0
        if headPos then
            local distNow = vecLen(vecSub(headPos, projPos))
            flightFrac = math.min(1.0, math.max(0.0, 1.0 - (distNow / math.max(1.0, flightStartDist))))
        end
        local flightOrbitDeg = (settings.orbitMode ~= ORBIT_OFF) and ((flightFrac - 0.5) * 26.0) or 0.0
        local dynSideDeg = math.min(95, math.max(12, baseSideDeg - flightOrbitDeg))
        local sideRad = math.rad(dynSideDeg)

        local backOff = vecScale(lastVelDir, -camDist * math.cos(sideRad))
        local sideOff = vecScale(right, camDist * math.sin(sideRad) * sideSign)
        local desiredPos = vecAdd(projPos, vecAdd(backOff, vecAdd(sideOff, { x = 0.0, y = 0.0, z = heightOff })))

        -- Держим сам НОЖ строго в центре кадра, а за последние ~1.4 м до врага плавно переводим фокус на голову цели!
        local knifeFocus = vecAdd(projPos, vecScale(lastVelDir, 0.12))
        local lookTarget = knifeFocus
        if headPos then
            local distToHeadNow = vecLen(vecSub(headPos, projPos))
            local blendStart = math.max(settings.stopDistance + 1.4, 2.0)
            if distToHeadNow < blendStart then
                local blendT = 1.0 - math.max(0.0, (distToHeadNow - settings.stopDistance) / math.max(0.2, blendStart - settings.stopDistance))
                blendT = blendT * blendT * (3.0 - 2.0 * blendT)
                lookTarget = vecLerp(knifeFocus, headPos, blendT)
            end
        end

        local rollRad = math.rad((settings.dutchTiltDeg or 0) * (-sideSign))
        local desiredRot = applyRollToQuat(lookAtQuat(desiredPos, lookTarget), rollRad)

        -- В первые 0.15 с быстро подхватываем нож в кадр, затем летим плавно и мягко
        local posSpeed = (flightElapsed < 0.15) and 32.0 or 20.0
        local smoothPos = math.min(1.0, dt * posSpeed)
        local smoothRot = math.min(1.0, dt * 18.0)
        currentCamWorldPos = vecLerp(currentCamWorldPos, desiredPos, smoothPos)
        currentCamWorldRot = quatNlerp(currentCamWorldRot, desiredRot, smoothRot)

        applyWorldCamera(cam, currentCamWorldPos, currentCamWorldRot)

    elseif state == STATE_HOLD then
        if settings.holdAimToKeep and not isAimHeld() and not (aimFallbackActive and isPlayerEngineAiming(player)) then
            beginReturnPhase()
            return
        end

        holdElapsed = holdElapsed + dt
        if holdElapsed >= settings.holdDuration then
            beginReturnPhase()
            return
        end

        -- Если нож вообще пролетел мимо врага (не было попадания за 0.65 с и цель жива) — возвращаем камеру.
        -- Если же нож попал (даже если враг дёрнулся в полёте и удар пришёлся в тело вместо головы) — доигрываем кадр!
        if settings.targetFilter == TARGET_LETHAL and not isVirtualBullet then
            if (not projHitConfirmed) and holdElapsed >= 0.65 and not activeTargetKilled and not isTargetDeadOrDefeated(activeTarget) then
                beginReturnPhase()
                return
            end
        end

        local rawHeadPos = getTargetHeadPos(activeTarget) or virtualHitPos
        if rawHeadPos then
            if smoothedHeadPos then
                -- Мягкий «стедикам»: голова врага при ударе резко откидывается, камера следует плавно без рывка
                smoothedHeadPos = vecLerp(smoothedHeadPos, rawHeadPos, math.min(1.0, dt * 6.0))
            else
                smoothedHeadPos = rawHeadPos
            end
        end
        if smoothedHeadPos and holdCamWorldPos then
            local targetHoldPos = holdCamWorldPos
            if holdDirFlat and holdRightFlat then
                local t = math.min(1.0, holdElapsed / math.max(0.2, settings.holdDuration))
                local eased = 1.0 - (1.0 - t) * (1.0 - t)
                local sweepRad = math.rad(settings.orbitDegrees or 0) * orbitSweepSign * eased
                local curAz = holdStartAzimuth + sweepRad
                local targetDist = math.max(0.35, settings.stopDistance)
                -- Плавный подъём камеры («кран») + орбитальный облёт слева-направо / справа-налево
                local craneZ = holdBaseHeight + 0.09 * eased
                local backOffset = vecScale(holdDirFlat, -targetDist * math.cos(curAz))
                local sideOffset = vecScale(holdRightFlat, targetDist * math.sin(curAz))
                targetHoldPos = vecAdd(smoothedHeadPos, vecAdd(backOffset, vecAdd(sideOffset, { x = 0.0, y = 0.0, z = craneZ })))

                -- Короткий киношный импульс отдачи камеры в момент попадания (0.20 с)
                if settings.impactPunch and holdElapsed < 0.22 then
                    local decay = math.exp(-holdElapsed * 18.0)
                    local kick = math.sin(holdElapsed * 55.0) * 0.032 * decay
                    targetHoldPos = vecAdd(targetHoldPos, { x = holdRightFlat.x * kick, y = holdRightFlat.y * kick, z = kick * 0.6 })
                end
            end

            currentCamWorldPos = vecLerp(currentCamWorldPos, targetHoldPos, math.min(1.0, dt * 10.0))
            local holdRollDeg = (settings.dutchTiltDeg or 0) * ((orbitSweepSign ~= 0.0) and orbitSweepSign or (-sideSign)) * 0.85
            local desiredRot = applyRollToQuat(lookAtQuat(currentCamWorldPos, smoothedHeadPos), math.rad(holdRollDeg))
            currentCamWorldRot = quatNlerp(currentCamWorldRot, desiredRot, math.min(1.0, dt * 10.0))
            applyWorldCamera(cam, currentCamWorldPos, currentCamWorldRot)
        end

    elseif state == STATE_RETURN then
        returnElapsed = returnElapsed + dt
        local dur = math.max(0.05, settings.returnMs / 1000.0)
        local t = math.min(1.0, returnElapsed / dur)
        local eased = t * t * (3.0 - 2.0 * t)

        local zeroPos = { x = 0.0, y = 0.0, z = 0.0 }
        local idRot = { i = 0.0, j = 0.0, k = 0.0, r = 1.0 }
        local newLocalPos = vecLerp(returnStartLocalPos, zeroPos, eased)
        local newLocalRot = quatNlerp(returnStartLocalRot, idRot, eased)

        cam:SetLocalPosition(Vector4.new(newLocalPos.x, newLocalPos.y, newLocalPos.z, 1.0))
        cam:SetLocalOrientation(Quaternion.new(newLocalRot.i, newLocalRot.j, newLocalRot.k, newLocalRot.r))
        appliedLocalPos = newLocalPos
        appliedLocalRot = newLocalRot

        if fovActive then
            local targetReturnFOV = (isAimHeld() or isPlayerEngineAiming(player)) and fovStart or fovNormal
            fovCurrent = returnStartFOV + (targetReturnFOV - returnStartFOV) * eased
            cam:SetFOV(fovCurrent)
        end

        local curSlow = settings.impactSlowdown * (1.0 - eased)
        if curSlow > 1.0 then
            setSlowMo(curSlow)
        else
            clearSlowMo()
        end

        if t >= 1.0 then
            stopKillCamImmediately()
        end
    end
end)
