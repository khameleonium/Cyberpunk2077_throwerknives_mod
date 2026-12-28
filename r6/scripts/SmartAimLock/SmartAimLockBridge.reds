// SmartAimLockBridge: нативный redscript-мост для TargetingSystem.LookAt
// Устраняет ограничение CET Lua на передачу out-структуры AimRequest.
// Автор: Илья Ульянов (khameleonium)

public class SmartAimLockBridge {
    public static func LookAtTarget(player: ref<PlayerPuppet>, x: Float, y: Float, z: Float, duration: Float, processAsInput: Bool) -> Void {
        if !IsDefined(player) {
            return;
        }
        let req: AimRequest;
        req.lookAtTarget = new Vector4(x, y, z, 1.0);
        req.duration = duration;
        req.maxDuration = 0.5;
        req.easeIn = false;
        req.easeOut = false;
        req.precision = 0.002;
        req.adjustPitch = true;
        req.adjustYaw = true;
        req.checkRange = false;
        req.endOnCameraInputApplied = false;
        req.cameraInputMagToBreak = 999.0;
        req.cameraMouseInputMagToBreak = 999.0;
        req.endOnTargetReached = false;
        req.endOnAimingStopped = false;
        req.endOnTimeExceeded = false;
        req.processAsInput = processAsInput;
        GameInstance.GetTargetingSystem(player.GetGame()).LookAt(player, req);
    }

    public static func BreakLookAt(player: ref<PlayerPuppet>) -> Void {
        if IsDefined(player) {
            GameInstance.GetTargetingSystem(player.GetGame()).BreakLookAt(player);
        }
    }

    public static func HasClearLOS(player: ref<PlayerPuppet>, fx: Float, fy: Float, fz: Float, tx: Float, ty: Float, tz: Float) -> Bool {
        if !IsDefined(player) {
            return true;
        }
        let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(player.GetGame());
        if !IsDefined(sqs) {
            return true;
        }
        let tr: TraceResult;
        return !sqs.SyncRaycastByCollisionGroup(new Vector4(fx, fy, fz, 1.0), new Vector4(tx, ty, tz, 1.0), n"Static", tr, true, false);
    }
}
