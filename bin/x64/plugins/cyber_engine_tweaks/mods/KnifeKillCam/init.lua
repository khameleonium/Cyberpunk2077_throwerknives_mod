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

local defaults = {
    enabled = true,
    holdAimToKeep = true,
    allowAnyDamageableNPC = true,
    alwaysOnLastEnemy = true,
    chancePercent = 100,
    targetFilter = TARGET_LETHAL,
    headshotOnly = false,
    minDistance = 8,
    stopDistance = 0.8,
    holdDuration = 2.2,
    flightSlowdown = 50,
    impactSlowdown = 75,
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
local lastPlayerProjHash = nil
local isVirtualBullet = false
local virtualStartPos = nil
local virtualEndPos = nil
local virtualFlightDuration = 0.4

local projHitConfirmed = false
local projHitElapsed = 0.0
local activeTargetKilled = false
local lastProjectedLethal = nil
local pendingOnHitChecks = {} -- отложенная проверка реальной смерти через 0.06с после OnHit (когда HP уже списан!)

local flightElapsed = 0.0
local holdElapsed = 0.0
local returnElapsed = 0.0
local sideSign = 1.0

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
    local dilation = math.max(0.05, 1.0 - (percent / 100.0))
    if not isDilationApplied or math.abs(dilation - lastDilation) >= 0.005 then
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

local function findThrowTarget(player, trackedTarget)
    if isValidTarget(trackedTarget, false) then
        return trackedTarget
    end
    local ts = Game.GetTargetingSystem()
    if not ts then return nil end

    local target = ts:GetLookAtObject(player, false, false)
    if isValidTarget(target, false) then return target end

    target = ts:GetLookAtObject(player, true, false)
    if isValidTarget(target, false) then return target end

    -- В режиме «Только смертельное попадание» НЕ захватываем случайного NPC в широком 10°-конусе,
    -- чтобы камера не улетала при броске мимо врага!
    if settings.targetFilter == TARGET_LETHAL then
        return nil
    end

    -- Резервный поиск ближайшего NPC в конусе ~10° от прицела (для упреждения по бегущим и бросков навесом)
    local okClosest, closestObj = pcall(function()
        local q = nil
        local okQ, qNpc = pcall(function() return Game.TSQ_NPC() end)
        if okQ and qNpc then
            q = qNpc
        else
            q = TargetSearchQuery.new()
        end
        q.testedSet = TargetingSet.Visible
        q.maxDistance = 80.0
        q.ignoreInstigator = true
        local obj, angleDist = ts:GetObjectClosestToCrosshair(player, EulerAngles.new(0.0, 0.0, 0.0), q)
        if obj and angleDist then
            local yaw = angleDist.Yaw or 0.0
            local pitch = angleDist.Pitch or 0.0
            if (yaw * yaw + pitch * pitch) <= 100.0 then
                return obj
            end
        end
        return nil
    end)
    if okClosest and isValidTarget(closestObj, false) then
        return closestObj
    end

    return nil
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
        -- 1) Предпросмотр урона движка (projectionPipeline): движок считает базовый урон без стелс/крит-бонусов,
        --    поэтому вне боя (в стелсе) учитываем реалистичный множитель ~2.2x, а в бою ~1.35x!
        if lastProjectedLethal and (os.clock() - lastProjectedLethal.time) <= 0.85 then
            local okHash, tHash = pcall(function() return target:GetEntityID().hash end)
            if okHash and tHash and tHash == lastProjectedLethal.targetHash then
                if lastProjectedLethal.willKill then return true end
                local player = Game.GetPlayer()
                local inStealth = player and IsDefined(player) and (not player:IsInCombat())
                local mult = inStealth and 2.2 or 1.35
                if lastProjectedLethal.dmg and lastProjectedLethal.curHp and lastProjectedLethal.curHp > 0 then
                    return (lastProjectedLethal.dmg * mult) >= lastProjectedLethal.curHp
                end
                return false
            end
        end
        -- 2) Запасная оценка по реальным статам оружия и HP врага
        local okEst, estLethal = pcall(function()
            local sps = Game.GetStatPoolsSystem()
            local curHp = sps:GetStatPoolValue(target:GetEntityID(), gamedataStatPoolType.Health, false)
            local player = Game.GetPlayer()
            local weapon = player and ScriptedPuppet.GetActiveWeapon(player) or nil
            if weapon and IsDefined(weapon) and type(curHp) == "number" and curHp > 0.0 then
                local ss = Game.GetStatsSystem()
                local dmg = ss:GetStatValue(weapon:GetEntityID(), gamedataStatType.DamagePerHit)
                if type(dmg) == "number" and dmg > 1.0 then
                    local mult = (not player:IsInCombat()) and 2.4 or 1.5
                    return (dmg * mult) >= curHp
                end
            end
            return false
        end)
        return okEst and estLethal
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
    return cosAngle >= 0.9969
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
    -- Ставим точку крупного плана ТОЧНО на заданной дистанции stopDistance от головы врага
    -- (строго вдоль текущей линии подлёта, чтобы не было бокового скачка и отставания на 2–3 м!)
    if camPos and headPos then
        local targetDist = math.max(0.3, settings.stopDistance)
        local fromHead = vecSub(camPos, headPos)
        local d = vecLen(fromHead)
        local dirFromHead = (d > 0.05)
            and vecScale(fromHead, 1.0 / d)
            or vecScale(lastVelDir or { x = 0.0, y = 1.0, z = 0.0 }, -1.0)
        camPos = vecAdd(headPos, vecScale(dirFromHead, targetDist))
    end
    holdCamWorldPos = camPos
    setSlowMo(settings.impactSlowdown)
end

local function initCameraScene(cam, startPos, headPos, slowPercent)
    state = STATE_FOLLOW
    flightElapsed = 0.0
    holdElapsed = 0.0
    returnElapsed = 0.0
    sideSign = -sideSign

    lastProjPos = startPos
    lastVelDir = vecNorm(vecSub(headPos, startPos))
    smoothedHeadPos = { x = headPos.x, y = headPos.y, z = headPos.z }

    local pPos, pRot = getParentCameraTransform(cam)
    currentCamWorldPos = pPos
    currentCamWorldRot = pRot
    appliedLocalPos = { x = 0.0, y = 0.0, z = 0.0 }
    appliedLocalRot = { i = 0.0, j = 0.0, k = 0.0, r = 1.0 }

    -- Если игрок был в зуме (например, снайперский прицел), плавно расширяем FOV до обычного
    fovNormal = getPlayerNormalFOV()
    local okFov, curFov = pcall(function() return cam:GetFOV() end)
    if okFov and type(curFov) == "number" and curFov > 1.0 and curFov < (fovNormal - 1.5) then
        fovActive = true
        fovStart = curFov
        fovCurrent = curFov
        fovElapsed = 0.0
    else
        fovActive = false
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

        local targetHash = target:GetEntityID().hash
        local ts = Game.GetTargetingSystem()
        if not ts then return false end

        local q = TSQ_NPC()
        q.testedSet = TargetingSet.Complete
        q.maxDistance = 30.0
        q.ignoreInstigator = true
        local okParts, parts = ts:GetTargetParts(player, q)
        if not okParts or not parts then return false end

        local checked = {}
        for _, part in ipairs(parts) do
            local ent = part:GetComponent() and part:GetComponent():GetEntity() or nil
            if ent and IsDefined(ent) and ent:IsA("NPCPuppet") then
                local h = ent:GetEntityID().hash
                if h ~= targetHash and not checked[h] then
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

-- Запуск для метательного оружия (реальный летящий нож/топор)
local function tryStartThrowableKillCam(projectile, eventData, trackedTarget)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if not (settings.allWeapons or settings.allowThrowable) then return end
    if isOverlayOpen then return end

    local player = Game.GetPlayer()
    if not player or not IsDefined(player) or player:IsDead() then return end

    local engineAiming = isPlayerEngineAiming(player)
    if settings.holdAimToKeep and not isAimHeld() and not engineAiming then return end

    local cam = player:GetFPPCameraComponent()
    if not cam then return end

    local projHash = nil
    pcall(function() projHash = projectile:GetEntityID().hash end)
    if not projHash or projHash ~= lastPlayerProjHash then
        return
    end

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

    local target = findThrowTarget(player, trackedTarget)
    if not target then return end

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
    isVirtualBullet = false
    projHitConfirmed = false
    projHitElapsed = 0.0
    activeTargetKilled = false
    initCameraScene(cam, startPos, headPos, settings.flightSlowdown)
end

-- Запуск по реальному попаданию (проверенному после списания HP)
local function tryStartConfirmedKillCam(target, hitPos, knownLethal)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if isOverlayOpen then return end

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
    -- Плавный стремительный полёт пули/доезд камеры: 0.22–0.55 сек
    virtualFlightDuration = math.min(0.55, math.max(0.20, dist / 55.0))

    initCameraScene(cam, startPos, aimFocus, settings.impactSlowdown)
end

-- Фильтр OnHit: в REDengine ScriptedPuppet.OnHit срабатывает ДО списания HP,
-- поэтому для TARGET_LETHAL мы планируем точную проверку смерти через 0.06 сек!
local function tryStartOnHitKillCam(target, evt)
    if not settings.enabled or (state ~= STATE_IDLE and state ~= STATE_RETURN) then return end
    if isOverlayOpen then return end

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
        if weapon:IsThrowable() then
            if AttackData.IsMelee(atype) then return false end
            return settings.allWeapons or settings.allowThrowable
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

-- ---------- Меню настроек на русском (Native Settings UI) ----------

local function setupMenu()
    local nativeSettings = GetMod("nativeSettings")
    if not nativeSettings then return end

    if not nativeSettings.pathExists("/KnifeKillCam") then
        nativeSettings.addTab("/KnifeKillCam", "Камера броска")
    end

    if nativeSettings.pathExists("/KnifeKillCam/main") then
        nativeSettings.removeSubcategory("/KnifeKillCam/main")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/main", "Условия срабатывания")

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        "Включить Kill-Cam",
        "Камера летит за снарядом к врагу, останавливается рядом с головой и показывает попадание крупным планом.",
        settings.enabled, defaults.enabled,
        function(v)
            settings.enabled = v
            saveSettings()
            if not v then stopKillCamImmediately() end
        end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        "Показывать, пока удерживается прицел",
        "Если включено, эффект длится только пока вы держите кнопку прицеливания (L2 / ПКМ). Отпустите прицел в любой момент — камера сразу вернётся к глазам.",
        settings.holdAimToKeep, defaults.holdAimToKeep,
        function(v) settings.holdAimToKeep = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        "Любые поражаемые NPC (не только враги)",
        "Если включено, камера срабатывает на любых NPC, которым можно нанести урон (прохожие, полиция, нейтралы), исключая союзников, детей и неуязвимых.",
        settings.allowAnyDamageableNPC, defaults.allowAnyDamageableNPC,
        function(v) settings.allowAnyDamageableNPC = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        "Всегда на последнем враге в бою",
        "Если включено, последний живой враг в перестрелке (в радиусе 30 м) гарантированно получает киношный Kill-Cam, даже если общий «Шанс срабатывания» снижен (например, до 25–30%).",
        settings.alwaysOnLastEnemy, defaults.alwaysOnLastEnemy,
        function(v) settings.alwaysOnLastEnemy = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/main",
        "Шанс срабатывания (%)",
        "Вероятность включения камеры при подходящем броске/выстреле (100% — всегда, 30–50% — для редких киношных моментов).",
        0, 100, 5,
        settings.chancePercent, defaults.chancePercent,
        function(v) settings.chancePercent = v; saveSettings() end
    )

    nativeSettings.addSelectorString(
        "/KnifeKillCam/main",
        "Какие враги подходят",
        "Фильтр целей: все враги, только сильные (элита, 2+ полоски, боссы) или только смертельный выстрел/бросок.",
        {
            [1] = "Все враги",
            [2] = "Сильные враги (элита / боссы)",
            [3] = "Только смертельное попадание",
        },
        settings.targetFilter, defaults.targetFilter,
        function(v) settings.targetFilter = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/main",
        "Только хэдшот / крит",
        "Срабатывает только при попадании в голову или критическом ударе.",
        settings.headshotOnly, defaults.headshotOnly,
        function(v) settings.headshotOnly = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/main",
        "Мин. дистанция (м)",
        "Ближе этой дистанции камера не включается, чтобы не дёргаться в ближнем бою.",
        3, 40, 1,
        settings.minDistance, defaults.minDistance,
        function(v) settings.minDistance = v; saveSettings() end
    )

    if nativeSettings.pathExists("/KnifeKillCam/weapons") then
        nativeSettings.removeSubcategory("/KnifeKillCam/weapons")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/weapons", "Типы оружия")

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Применять ко ВСЕМ видам оружия",
        "Включает Kill-Cam для любого метательного и огнестрельного оружия сразу (игнорируя галочки ниже).",
        settings.allWeapons, defaults.allWeapons,
        function(v) settings.allWeapons = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Метательное (ножи, топоры)",
        "Камера летит за реальным физическим ножом или топором.",
        settings.allowThrowable, defaults.allowThrowable,
        function(v) settings.allowThrowable = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Пистолеты и револьверы",
        "Камера летит к месту попадания при выстреле из пистолета или револьвера.",
        settings.allowPistols, defaults.allowPistols,
        function(v) settings.allowPistols = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Снайперские и точные винтовки",
        "Камера летит к месту попадания при выстреле из снайперской или точной винтовки.",
        settings.allowSnipers, defaults.allowSnipers,
        function(v) settings.allowSnipers = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Штурмовые винтовки",
        "Камера летит к месту попадания при выстреле из штурмовой винтовки.",
        settings.allowRifles, defaults.allowRifles,
        function(v) settings.allowRifles = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "Дробовики",
        "Камера летит к месту попадания при выстреле из дробовика.",
        settings.allowShotguns, defaults.allowShotguns,
        function(v) settings.allowShotguns = v; saveSettings() end
    )

    nativeSettings.addSwitch(
        "/KnifeKillCam/weapons",
        "ПП и пулемёты",
        "Камера летит к месту попадания при выстреле из пистолета-пулемёта или пулемёта.",
        settings.allowSMG, defaults.allowSMG,
        function(v) settings.allowSMG = v; saveSettings() end
    )

    if nativeSettings.pathExists("/KnifeKillCam/camera") then
        nativeSettings.removeSubcategory("/KnifeKillCam/camera")
    end
    nativeSettings.addSubcategory("/KnifeKillCam/camera", "Камера и замедление")

    nativeSettings.addRangeFloat(
        "/KnifeKillCam/camera",
        "Остановка перед врагом (м)",
        "Реальная дистанция крупного плана до головы врага (0.3–0.6 м — очень крупно, 1.0 м — средний план).",
        0.3, 3.0, 0.1, "%.1f",
        settings.stopDistance, defaults.stopDistance,
        function(v) settings.stopDistance = v; saveSettings() end
    )

    nativeSettings.addRangeFloat(
        "/KnifeKillCam/camera",
        "Показ попадания (сек)",
        "Максимальное время удержания крупного плана головы врага после попадания.",
        0.5, 4.0, 0.1, "%.1f",
        settings.holdDuration, defaults.holdDuration,
        function(v) settings.holdDuration = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        "Замедление в полёте (%)",
        "Степень замедления времени, пока нож летит к цели.",
        0, 95, 5,
        settings.flightSlowdown, defaults.flightSlowdown,
        function(v) settings.flightSlowdown = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        "Замедление при попадании (%)",
        "Степень замедления времени во время крупного плана попадания в голову.",
        0, 95, 5,
        settings.impactSlowdown, defaults.impactSlowdown,
        function(v) settings.impactSlowdown = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        "Скорость возврата к глазам (мс)",
        "За сколько миллисекунд камера резко возвращается обратно к Ви.",
        100, 1000, 50,
        settings.returnMs, defaults.returnMs,
        function(v) settings.returnMs = v; saveSettings() end
    )

    nativeSettings.addRangeInt(
        "/KnifeKillCam/camera",
        "Выход из зума прицела (мс)",
        "При стрельбе из прицела (например, снайперки) за сколько мс угол обзора (FOV) плавно расширяется до обычного.",
        0, 2000, 50,
        settings.fovRestoreMs, defaults.fovRestoreMs,
        function(v) settings.fovRestoreMs = v; saveSettings() end
    )
end

-- ---------- События CET ----------

registerForEvent("onInit", function()
    REASON = CName.new("KnifeKillCam")
    NO_CAMERA_CONTROL_ID = TweakDBID.new("GameplayRestriction.NoCameraControl")
    uiDefs = Game.GetAllBlackboardDefs().UI_System
    math.randomseed(os.time())

    cetVersionNum = tonumber((GetVersion():gsub('^v(%d+)%.(%d+)%.(%d+)(.*)', function(major, minor, patch, wip)
        return ('%d.%02d%02d%d'):format(major, minor, patch, (wip == '' and 0 or 1))
    end))) or 1.39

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
            if player and IsDefined(player) and NO_CAMERA_CONTROL_ID then
                Game.GetStatusEffectSystem():RemoveStatusEffect(player:GetEntityID(), NO_CAMERA_CONTROL_ID)
            end
        end)
    end)

    -- Для Reload All Mods внутри уже загруженной игры
    local pInit = Game.GetPlayer()
    registerPlayerInputListeners(pInit)
    -- Если от предыдущего теста остался завышенный FOV или NoCameraControl, сразу очищаем
    pcall(function()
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
                lastPlayerProjHash = this:GetEntityID().hash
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

    -- Отслеживаем реальный движковый предпросмотр урона (projectionPipeline),
    -- чтобы перед броском ножа точно знать, убьёт ли удар (включая элиту 100% HP и Полуоборот!)
    ObserveAfter("DamageSystem", "ModifyHitData", function(this, hitEvent)
        if not settings.enabled or settings.targetFilter ~= TARGET_LETHAL then return end
        pcall(function()
            if not hitEvent or not hitEvent.projectionPipeline then return end
            local target = hitEvent.target
            if not target or not IsDefined(target) or not target:IsA("NPCPuppet") then return end
            local attackData = hitEvent.attackData
            if not attackData or not IsDefined(attackData) then return end
            local inst = attackData:GetInstigator()
            if not inst or not IsDefined(inst) or not inst:IsPlayer() then return end
            local dmg = hitEvent.attackComputed:GetTotalAttackValue(gamedataStatPoolType.Health)
            local curHp = Game.GetStatPoolsSystem():GetStatPoolValue(target:GetEntityID(), gamedataStatPoolType.Health, false)
            if type(dmg) == "number" and type(curHp) == "number" and curHp > 0.0 then
                lastProjectedLethal = {
                    targetHash = target:GetEntityID().hash,
                    dmg = dmg,
                    curHp = curHp,
                    willKill = (dmg >= curHp * 0.98) or attackData:HasFlag(hitFlag.Kill),
                    time = os.clock(),
                }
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

    if state == STATE_IDLE then return end

    local ts = Game.GetTimeSystem()
    if isOverlayOpen or (ts and ts:IsPausedState()) then return end

    if uiDefs then
        local bbUI = Game.GetBlackboardSystem():Get(uiDefs)
        if bbUI and bbUI:GetBool(uiDefs.IsInMenu) then
            return
        end
    end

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
    if state == STATE_FOLLOW or state == STATE_HOLD then
        breakGamepadTargeting(player, cam)
    end

    -- Плавное расширение FOV из зума прицела до обычного FOV игрока во время FOLLOW и HOLD
    if fovActive and (state == STATE_FOLLOW or state == STATE_HOLD) then
        fovElapsed = fovElapsed + dt
        local durFov = settings.fovRestoreMs / 1000.0
        local tf = (durFov <= 0.001) and 1.0 or math.min(1.0, fovElapsed / durFov)
        local easedFov = tf * tf * (3.0 - 2.0 * tf)
        fovCurrent = fovStart + (fovNormal - fovStart) * easedFov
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
            if projPos.x == 0.0 and projPos.y == 0.0 and projPos.z == 0.0 then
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

        if headPos then
            local distToHead = vecLen(vecSub(headPos, projPos))
            if distToHead <= settings.stopDistance then
                beginHoldPhase()
                return
            end
        end

        local right = vecNorm(vecCross(lastVelDir, { x = 0.0, y = 0.0, z = 1.0 }))
        local desiredPos = vecAdd(
            vecSub(projPos, vecScale(lastVelDir, 0.55)),
            vecAdd(vecScale(right, 0.22 * sideSign), { x = 0.0, y = 0.0, z = 0.12 })
        )
        local lookTarget = headPos or vecAdd(projPos, vecScale(lastVelDir, 2.0))
        local desiredRot = lookAtQuat(desiredPos, lookTarget)

        local smoothPos = math.min(1.0, dt * 18.0)
        local smoothRot = math.min(1.0, dt * 14.0)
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

        -- Если выбран режим «Только смертельное попадание» — как только нож реально попал,
        -- проверяем, погиб ли враг (убирает зависание камеры на живом враге, например при ударе рукоятью или промахе в плечо!)
        if settings.targetFilter == TARGET_LETHAL and not isVirtualBullet then
            if projHitConfirmed then
                projHitElapsed = projHitElapsed + dt
                if projHitElapsed >= 0.08 and not activeTargetKilled and not isTargetDeadOrDefeated(activeTarget) then
                    beginReturnPhase()
                    return
                end
            elseif holdElapsed >= 0.65 and not activeTargetKilled and not isTargetDeadOrDefeated(activeTarget) then
                -- Защита на случай пролёта мимо цели рядом с головой без коллизии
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
            currentCamWorldPos = vecLerp(currentCamWorldPos, holdCamWorldPos, math.min(1.0, dt * 10.0))
            local desiredRot = lookAtQuat(currentCamWorldPos, smoothedHeadPos)
            currentCamWorldRot = quatNlerp(currentCamWorldRot, desiredRot, math.min(1.0, dt * 9.0))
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
