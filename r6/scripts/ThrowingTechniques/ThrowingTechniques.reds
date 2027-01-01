// ============================================================================
// ThrowingTechniques — Стили метания ножей с прогрессией от «Хладнокровия»
// Автор: Илья Ульянов (khameleonium)
// Версия игры: Cyberpunk 2077 2.51 (redscript + Codeware + Mod Settings)
//
// Настройки и полное описание стилей: Настройки -> Моды -> Стили метания.
//
// Как менять стиль метания:
//   1) В колесе выбора оружия (Alt / LB / L1): наведитесь на ячейку с ножом и
//      нажимайте кнопки переключения гранат/способностей (◀/▶, Q/E, колесо мыши) —
//      каждая из 3 ячеек оружия запоминает СВОЙ независимый стиль метания!
//   2) Прямо в бою: быстрое двойное нажатие прицела (L2 / ПКМ) переключает стиль
//      для текущего ножа в руках (и сохраняет его за этой ячейкой).
//
// Стили метания:
//   • Безоборотка  — стандартный бросок игры
//   • Полуоборот   — ближний удар (выход рукоятью вперёд, пол-оборота за 1.35 м)
//   • Вращательное — вращение 1 об./2 м; нечётн. остриём, чётн. рукоятью (отскок + шок)
//   • Безоборотка+ — дальний прямой бросок за счёт более долгого отката
// ============================================================================

module ThrowingTechniques

public enum EThrowingStyle {
    Standard = 0,       // Безоборотка
    HalfSpin = 1,       // Полуоборот
    Rotational = 2,     // Вращательное метание
    ExtendedNoSpin = 3  // Безоборотка+
}

public enum ECoolMasteryTier {
    Novice = 0,   // Хладнокровие < 9
    Pro = 1,      // Хладнокровие 9–14 (рекомендуемый эталон)
    Phenom = 2,   // Хладнокровие 15–19
    Legend = 3    // Хладнокровие 20
}

// ============================================================================
// 1. Настройки мода в меню «Настройки -> Моды -> Стили метания» (Mod Settings)
// ============================================================================

public class ThrowingTechConfig {

    // --- Основные настройки ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-Enabled")
    @runtimeProperty("ModSettings.description", "TT-Desc-Enabled")
    public let enabled: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-ScaleWithCool")
    @runtimeProperty("ModSettings.description", "TT-Desc-ScaleWithCool")
    public let scaleWithCool: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-DoubleTapSwitch")
    @runtimeProperty("ModSettings.description", "TT-Desc-DoubleTapSwitch")
    public let enableDoubleTapAimSwitch: Bool = false;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AxeRule")
    @runtimeProperty("ModSettings.description", "TT-Desc-AxeRule")
    public let enableAxeRotationalRule: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-DelayDespawn")
    @runtimeProperty("ModSettings.description", "TT-Desc-DelayDespawn")
    public let delayKnifeDespawn: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-DespawnSec")
    @runtimeProperty("ModSettings.description", "TT-Desc-DespawnSec")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.5")
    @runtimeProperty("ModSettings.max", "15.0")
    public let knifeDespawnDelaySec: Float = 5.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-SoundRumble")
    @runtimeProperty("ModSettings.description", "TT-Desc-SoundRumble")
    public let enableSoundAndRumble: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-General")
    @runtimeProperty("ModSettings.category.order", "1")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-StdKnifeSpeed")
    @runtimeProperty("ModSettings.description", "TT-Desc-StdKnifeSpeed")
    @runtimeProperty("ModSettings.step", "0.05")
    @runtimeProperty("ModSettings.min", "0.40")
    @runtimeProperty("ModSettings.max", "1.50")
    public let standardKnifeSpeedMult: Float = 1.0;

    // --- Рикошет ножа (открывается на ранге «Легенда» — Хладнокровие 20) ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Ricochet")
    @runtimeProperty("ModSettings.category.order", "2")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-Ricochet")
    @runtimeProperty("ModSettings.description", "TT-Desc-Ricochet")
    public let enableRicochet: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Ricochet")
    @runtimeProperty("ModSettings.category.order", "2")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RicochetPreview")
    @runtimeProperty("ModSettings.description", "TT-Desc-RicochetPreview")
    public let ricochetShowPreview: Bool = false;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Ricochet")
    @runtimeProperty("ModSettings.category.order", "2")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RicochetMagnet")
    @runtimeProperty("ModSettings.description", "TT-Desc-RicochetMagnet")
    public let ricochetMagnetism: Bool = false;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Ricochet")
    @runtimeProperty("ModSettings.category.order", "2")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RicochetAngle")
    @runtimeProperty("ModSettings.description", "TT-Desc-RicochetAngle")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "25")
    @runtimeProperty("ModSettings.max", "85")
    public let ricochetMaxAngle: Int32 = 60;

    // --- Реакции врагов (баланс) ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-LongRangeAlert")
    @runtimeProperty("ModSettings.description", "TT-Desc-LongRangeAlert")
    public let enableLongRangeAlert: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-LongRangeDist")
    @runtimeProperty("ModSettings.description", "TT-Desc-LongRangeDist")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "35.0")
    public let longRangeAlertDist: Float = 12.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-LongRangeGrace")
    @runtimeProperty("ModSettings.description", "TT-Desc-LongRangeGrace")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "15.0")
    public let longRangeGraceSec: Float = 5.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-LongRangeSquad")
    @runtimeProperty("ModSettings.description", "TT-Desc-LongRangeSquad")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "40.0")
    public let longRangeSquadRadius: Float = 20.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-LongRangeReloc")
    @runtimeProperty("ModSettings.description", "TT-Desc-LongRangeReloc")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "15.0")
    public let longRangeRelocateDist: Float = 5.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-WitnessKill")
    @runtimeProperty("ModSettings.description", "TT-Desc-WitnessKill")
    public let enableWitnessKillReaction: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-WitnessDist")
    @runtimeProperty("ModSettings.description", "TT-Desc-WitnessDist")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "3.0")
    @runtimeProperty("ModSettings.max", "25.0")
    public let witnessKillRadius: Float = 12.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-WitnessHear")
    @runtimeProperty("ModSettings.description", "TT-Desc-WitnessHear")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "6.0")
    public let witnessCloseHearRadius: Float = 2.5;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-WitnessMove")
    @runtimeProperty("ModSettings.description", "TT-Desc-WitnessMove")
    public let witnessMoveToBody: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-ReactNeutral")
    @runtimeProperty("ModSettings.description", "TT-Desc-ReactNeutral")
    public let reactNeutralGangsAndPatrols: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodge")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodge")
    public let enableAntiDodge: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodgePct")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodgePct")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "0")
    @runtimeProperty("ModSettings.max", "100")
    public let antiDodgeReductionPct: Int32 = 80;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodgeHalf")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodgeHalf")
    public let antiDodgeHalfSpin: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodgeNoSpinPlus")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodgeNoSpinPlus")
    public let antiDodgeNoSpinPlus: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodgeRot")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodgeRot")
    public let antiDodgeRotational: Bool = false;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Reactions")
    @runtimeProperty("ModSettings.category.order", "3")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AntiDodgeStd")
    @runtimeProperty("ModSettings.description", "TT-Desc-AntiDodgeStd")
    public let antiDodgeStandard: Bool = false;

    // --- Индикатор на экране ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-ShowHud")
    @runtimeProperty("ModSettings.description", "TT-Desc-ShowHud")
    public let showHudLabel: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HudY")
    @runtimeProperty("ModSettings.description", "TT-Desc-HudY")
    @runtimeProperty("ModSettings.step", "2.0")
    @runtimeProperty("ModSettings.min", "-250.0")
    @runtimeProperty("ModSettings.max", "300.0")
    public let hudOffsetY: Float = 0.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HudX")
    @runtimeProperty("ModSettings.description", "TT-Desc-HudX")
    @runtimeProperty("ModSettings.step", "2.0")
    @runtimeProperty("ModSettings.min", "-250.0")
    @runtimeProperty("ModSettings.max", "400.0")
    public let hudOffsetX: Float = 20.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HudFont")
    @runtimeProperty("ModSettings.description", "TT-Desc-HudFont")
    @runtimeProperty("ModSettings.step", "1")
    @runtimeProperty("ModSettings.min", "14")
    @runtimeProperty("ModSettings.max", "44")
    public let hudFontSize: Int32 = 26;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-Rangefinder")
    @runtimeProperty("ModSettings.description", "TT-Desc-Rangefinder")
    public let showRangefinder: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HUD")
    @runtimeProperty("ModSettings.category.order", "4")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RangeHints")
    @runtimeProperty("ModSettings.description", "TT-Desc-RangeHints")
    public let rangefinderColorHints: Bool = true;

    // --- Полуоборот ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfEnable")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfEnable")
    public let enableHalfSpin: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfDist")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfDist")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "2.0")
    @runtimeProperty("ModSettings.max", "20.0")
    public let halfSpinMaxDist: Float = 8.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfDashBonus")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfDashBonus")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "5.0")
    public let halfSpinDashBonusDist: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfBossMult")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfBossMult")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "6.0")
    public let halfSpinBossMult: Float = 3.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfCdMult")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfCdMult")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "10.0")
    public let halfSpinCooldownMult: Float = 4.5;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfAlertDelay")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfAlertDelay")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "5.0")
    public let halfSpinAlertDelay: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfStamina")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfStamina")
    public let halfSpinEnableStaminaCost: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-HalfSpin")
    @runtimeProperty("ModSettings.category.order", "5")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-HalfRefund")
    @runtimeProperty("ModSettings.description", "TT-Desc-HalfRefund")
    public let halfSpinRefundStaminaOnPickup: Bool = true;

    // --- Вращательное метание ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotEnable")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotEnable")
    public let enableRotational: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotRange")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotRange")
    @runtimeProperty("ModSettings.step", "0.1")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let rotationalRangeMult: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotChance")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotChance")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "50")
    @runtimeProperty("ModSettings.max", "100")
    public let rotationalPrimaryChance: Int32 = 80;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotStun")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotStun")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "8.0")
    public let rotationalStunSec: Float = 3.5;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotStrongPct")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotStrongPct")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "20")
    @runtimeProperty("ModSettings.max", "100")
    public let rotationalStrongStunPct: Int32 = 55;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotBossStun")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotBossStun")
    @runtimeProperty("ModSettings.step", "0.25")
    @runtimeProperty("ModSettings.min", "0.5")
    @runtimeProperty("ModSettings.max", "3.0")
    public let rotationalBossStunSec: Float = 1.25;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotCdMult")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotCdMult")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let rotationalCooldownMult: Float = 1.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotSpinMeters")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotSpinMeters")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "10.0")
    public let rotationalSpinMetersPerRev: Float = 4.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotSpinRules")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotSpinRules")
    public let rotationalSpinAffectsRules: Bool = false;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-RotKnifeSpeed")
    @runtimeProperty("ModSettings.description", "TT-Desc-RotKnifeSpeed")
    @runtimeProperty("ModSettings.step", "0.05")
    @runtimeProperty("ModSettings.min", "0.40")
    @runtimeProperty("ModSettings.max", "1.50")
    public let rotationalKnifeSpeedMult: Float = 1.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AxeSpinMeters")
    @runtimeProperty("ModSettings.description", "TT-Desc-AxeSpinMeters")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "10.0")
    public let axeSpinMetersPerRev: Float = 4.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-Rotational")
    @runtimeProperty("ModSettings.category.order", "6")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-AxeSpeed")
    @runtimeProperty("ModSettings.description", "TT-Desc-AxeSpeed")
    @runtimeProperty("ModSettings.step", "0.05")
    @runtimeProperty("ModSettings.min", "0.40")
    @runtimeProperty("ModSettings.max", "1.50")
    public let axeFlightSpeedMult: Float = 1.0;

    // --- Безоборотка+ ---

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinEnable")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinEnable")
    public let enableExtendedNoSpin: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinRange")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinRange")
    @runtimeProperty("ModSettings.step", "0.1")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let noSpinRangeMult: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinSpeed")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinSpeed")
    @runtimeProperty("ModSettings.step", "0.05")
    @runtimeProperty("ModSettings.min", "0.40")
    @runtimeProperty("ModSettings.max", "1.50")
    public let noSpinPlusSpeedMult: Float = 1.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinCdMult")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinCdMult")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "10.0")
    public let noSpinCooldownMult: Float = 4.0;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinStamina")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinStamina")
    public let noSpinEnableStaminaCost: Bool = true;

    @runtimeProperty("ModSettings.mod", "TT-Mod-Name")
    @runtimeProperty("ModSettings.category", "TT-Cat-NoSpinPlus")
    @runtimeProperty("ModSettings.category.order", "7")
    @runtimeProperty("ModSettings.displayName", "TT-Opt-NoSpinStaminaPct")
    @runtimeProperty("ModSettings.description", "TT-Desc-NoSpinStaminaPct")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "0")
    @runtimeProperty("ModSettings.max", "100")
    public let noSpinStaminaCostPct: Int32 = 50;
}

// ============================================================================
// 2. Вспомогательные функции для вращения модели летящего ножа
// ============================================================================

public class TTMeshSnapshot {
    public let comp: wref<IPlacedComponent>;
    public let basePos: Vector4;
    public let baseRot: Quaternion;
}

public class TTMeshHelper {
    public static func CaptureSnapshots(entity: ref<Entity>) -> array<ref<TTMeshSnapshot>> {
        let result: array<ref<TTMeshSnapshot>>;
        if !IsDefined(entity) {
            return result;
        }
        let comps: array<ref<IComponent>> = entity.GetComponents();
        let i: Int32 = 0;
        while i < ArraySize(comps) {
            let comp = comps[i];
            let isVisual: Bool = IsDefined(comp as IVisualComponent) && !IsDefined(comp as LightComponent);
            let isSkinned: Bool = IsDefined(comp as ISkinableComponent);
            if isVisual || isSkinned {
                let placed = comp as IPlacedComponent;
                if IsDefined(placed) {
                    let snap = new TTMeshSnapshot();
                    snap.comp = placed;
                    snap.basePos = placed.GetLocalPosition();
                    snap.baseRot = placed.GetLocalOrientation();
                    if Quaternion.MagnitudeSq(snap.baseRot) < 0.01 {
                        Quaternion.SetIdentity(snap.baseRot);
                    }
                    ArrayPush(result, snap);
                }
            }
            i += 1;
        }
        return result;
    }

    public static func ApplySpinAngle(snapshots: array<ref<TTMeshSnapshot>>, angleDeg: Float) -> Void {
        let spinQ: Quaternion;
        Quaternion.SetAxisAngle(spinQ, new Vector4(1.0, 0.0, 0.0, 0.0), Deg2Rad(angleDeg));
        let i: Int32 = 0;
        while i < ArraySize(snapshots) {
            let snap = snapshots[i];
            if IsDefined(snap) && IsDefined(snap.comp) {
                let newRot: Quaternion = snap.baseRot * spinQ;
                Quaternion.Normalize(newRot);
                snap.comp.SetLocalOrientation(newRot);
            }
            i += 1;
        }
    }
}

// ============================================================================
// 3. Главная система стилей (независимо на каждую из 3 ячеек оружия!)
// ============================================================================

public class TTLowStaminaFlashEndCallback extends DelayCallback {
    public let sys: wref<ThrowingTechSystem>;

    public func Call() -> Void {
        if IsDefined(this.sys) {
            this.sys.RefreshHudLabel();
        }
    }
}

public class TTRangefinderTickCallback extends DelayCallback {
    public let sys: wref<ThrowingTechSystem>;
    public let player: wref<PlayerPuppet>;
    public let token: Int32;

    public func Call() -> Void {
        if IsDefined(this.sys) && IsDefined(this.player) {
            this.sys.OnRangefinderTick(this.player, this.token);
        }
    }
}

public class ThrowingTechSystem extends ScriptableSystem {
    private let m_weaponRoster: wref<WeaponRosterGameController>;
    private let m_crosshairContainer: wref<gameuiCrosshairContainerController>;
    private let m_recentProjectiles: array<wref<MeleeProjectile>>;
    private let m_previewModsApplied: Bool;
    private let m_previewWeaponID: StatsObjectID;
    private let m_previewPlayerID: StatsObjectID;
    private let m_previewWeaponMods: array<ref<gameStatModifierData>>;
    private let m_previewPlayerMod: ref<gameStatModifierData>;
    private let m_antiDodgeThrowRollTime: Float;
    private let m_antiDodgeUntilTime: Float;
    private let m_antiDodgeSuppressActive: Bool;
    private let m_aimAntiDodgeTargetId: EntityID;
    private let m_aimAntiDodgeUntilTime: Float;
    private let m_aimAntiDodgeSuppress: Bool;
    private let m_lowStaminaFlashUntil: Float;
    private let m_lastLowStamFeedbackTime: Float;
    private let m_rangefinderToken: Int32;
    private let m_rangefinderActive: Bool;

    public func RegisterCrosshairContainer(ctrl: ref<gameuiCrosshairContainerController>) -> Void {
        this.m_crosshairContainer = ctrl;
    }

    public func PlayRumblePreset(player: ref<PlayerPuppet>, presetName: String) -> Void {
        if !IsDefined(player) {
            return;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableSoundAndRumble {
            return;
        }
        let rumbleName: CName = TDB.GetCName(TDBID.Create("rumble.local." + presetName));
        if IsNameValid(rumbleName) {
            GameObject.PlaySound(player, rumbleName);
        }
    }

    public func PlayStyleSwitchFeedback(player: ref<PlayerPuppet>) -> Void {
        if !IsDefined(player) {
            return;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableSoundAndRumble {
            return;
        }
        GameInstance.GetAudioSystem(player.GetGame()).Play(n"ui_menu_onpress");
        this.PlayRumblePreset(player, "light_fast");
    }

    public func PlayLowStaminaFeedback(player: ref<PlayerPuppet>) -> Void {
        if !IsDefined(player) {
            return;
        }
        let game: GameInstance = player.GetGame();
        let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
        if (now - this.m_lastLowStamFeedbackTime) >= 0.0 && (now - this.m_lastLowStamFeedbackTime) < 0.45 {
            return;
        }
        this.m_lastLowStamFeedbackTime = now;
        this.m_lowStaminaFlashUntil = now + 0.90;

        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if cfg.enabled && cfg.enableSoundAndRumble {
            GameInstance.GetAudioSystem(game).Play(n"ui_menu_item_crafting_fail");
            this.PlayRumblePreset(player, "medium_pulse");
        }
        this.RefreshHudLabel();

        let cb = new TTLowStaminaFlashEndCallback();
        cb.sys = this;
        GameInstance.GetDelaySystem(game).DelayCallback(cb, 0.95, false);
    }

    public func IsLowStaminaFlashActive(game: GameInstance) -> Bool {
        let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
        return now <= this.m_lowStaminaFlashUntil;
    }

    public func PlayButtHitFeedback(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>) -> Void {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableSoundAndRumble {
            return;
        }
        if IsDefined(npc) {
            GameObject.PlaySoundEvent(npc, n"w_melee_finisher_savage_sling_throw_impact_npc");
        }
        if IsDefined(player) {
            this.PlayRumblePreset(player, "light_fast");
        }
    }

    public func PlayHalfSpinImpactFeedback(player: ref<PlayerPuppet>) -> Void {
        if IsDefined(player) {
            this.PlayRumblePreset(player, "medium_pulse");
        }
    }

    public func IsPlayerDashingOrSliding(player: ref<PlayerPuppet>) -> Bool {
        if !IsDefined(player) {
            return false;
        }
        let game: GameInstance = player.GetGame();
        let bb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
        if IsDefined(bb) {
            let loco: Int32 = bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Locomotion);
            if loco == EnumInt(gamePSMLocomotionStates.Dodge)
                || loco == EnumInt(gamePSMLocomotionStates.DodgeAir)
                || loco == EnumInt(gamePSMLocomotionStates.Slide)
                || loco == EnumInt(gamePSMLocomotionStates.SlideFall)
                || loco == EnumInt(gamePSMLocomotionStates.CrouchDodge)
            {
                return true;
            }
            let locoDet: Int32 = bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.LocomotionDetailed);
            if locoDet == EnumInt(gamePSMDetailedLocomotionStates.Slide)
                || locoDet == EnumInt(gamePSMDetailedLocomotionStates.SlideFall)
                || locoDet == EnumInt(gamePSMDetailedLocomotionStates.Dodge)
                || locoDet == EnumInt(gamePSMDetailedLocomotionStates.DodgeAir)
            {
                return true;
            }
        }
        return StatusEffectSystem.ObjectHasStatusEffectWithTag(player, n"JustDodged");
    }

    public func GetEffectiveHalfSpinMaxDist(player: ref<PlayerPuppet>, tier: ECoolMasteryTier) -> Float {
        let baseDist: Float = this.GetHalfSpinMaxDist(tier);
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if cfg.halfSpinDashBonusDist > 0.05 && this.IsPlayerDashingOrSliding(player) {
            return baseDist + cfg.halfSpinDashBonusDist;
        }
        return baseDist;
    }

    public func StartRangefinder(player: ref<PlayerPuppet>) -> Void {
        if !IsDefined(player) {
            return;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.showRangefinder {
            this.StopRangefinder();
            return;
        }
        this.m_rangefinderToken += 1;
        this.m_rangefinderActive = true;
        this.OnRangefinderTick(player, this.m_rangefinderToken);
    }

    public func StopRangefinder() -> Void {
        this.m_rangefinderToken += 1;
        this.m_rangefinderActive = false;
        if IsDefined(this.m_crosshairContainer) {
            this.m_crosshairContainer.TT_HideRangefinder();
        }
    }

    public func OnRangefinderTick(player: ref<PlayerPuppet>, token: Int32) -> Void {
        if !this.m_rangefinderActive || token != this.m_rangefinderToken || !IsDefined(player) || player.IsDead() {
            if IsDefined(this.m_crosshairContainer) {
                this.m_crosshairContainer.TT_HideRangefinder();
            }
            return;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.showRangefinder {
            this.StopRangefinder();
            return;
        }
        let game: GameInstance = player.GetGame();
        let bb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
        let weapon: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(player);
        let isTargeting: Bool = IsDefined(bb) && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.MeleeWeapon) == EnumInt(gamePSMMeleeWeapon.Targeting);
        let isKnife: Bool = this.IsKnifeWeapon(weapon);
        let isImmersiveAxe: Bool = !isKnife && this.IsAxeWeapon(weapon) && cfg.enableAxeRotationalRule;
        if !isTargeting || (!isKnife && !isImmersiveAxe) {
            this.StopRangefinder();
            return;
        }

        if IsDefined(this.m_crosshairContainer) {
            let dist: Float = -1.0;
            let origin: Vector4 = player.GetWorldPosition();
            let cam: ref<FPPCameraComponent> = player.GetFPPCameraComponent();
            if IsDefined(cam) {
                origin = Matrix.GetTranslation(cam.GetLocalToWorld());
            }
            let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(game);
            if IsDefined(ts) {
                // Берём точную 3D-точку поверхности под прицелом (голова/грудь врага или стена),
                // а не координаты ног NPC — так дистанция 1-в-1 совпадает с реальной точкой попадания ножа!
                let lookPos: Vector4 = ts.GetLookAtPosition(player, true, false);
                if !Vector4.IsZero(lookPos) {
                    dist = Vector4.Distance(origin, lookPos);
                } else {
                    let lookObj: ref<GameObject> = ts.GetLookAtObject(player, false, false);
                    if IsDefined(lookObj) && lookObj.IsNPC() {
                        let chestPos: Vector4 = lookObj.GetWorldPosition() + new Vector4(0.0, 0.0, 1.35, 0.0);
                        dist = Vector4.Distance(origin, chestPos);
                    }
                }
            }

            if dist > 0.2 && dist < 80.0 {
                let ru: Bool = this.IsRussianUI();
                let tenths: Int32 = RoundMath(dist * 10.0);
                let whole: Int32 = tenths / 10;
                let frac: Int32 = tenths - (whole * 10);
                let distStr: String = IntToString(whole) + "." + IntToString(frac) + (ru ? " м" : " m");
                let hintStr: String = "";
                let color: HDRColor = new HDRColor(0.92, 0.96, 1.0, 0.88);
                let style: EThrowingStyle = isKnife ? this.GetActiveStyle(player, weapon) : EThrowingStyle.Standard;
                let tier: ECoolMasteryTier = this.GetCoolTier(player);

                if cfg.rangefinderColorHints {
                    if !isImmersiveAxe && Equals(style, EThrowingStyle.HalfSpin) {
                        let effMax: Float = this.GetEffectiveHalfSpinMaxDist(player, tier);
                        let hasBoost: Bool = cfg.halfSpinDashBonusDist > 0.05 && this.IsPlayerDashingOrSliding(player);
                        if dist <= effMax {
                            color = new HDRColor(0.30, 0.98, 0.55, 0.95);
                            if hasBoost {
                                hintStr = ru ? "(РЫВОК)" : "(DASH)";
                            }
                        } else {
                            color = new HDRColor(1.0, 0.25, 0.25, 0.95);
                            hintStr = ru ? "(ДАЛЕКО)" : "(TOO FAR)";
                        }
                    } else if isImmersiveAxe || Equals(style, EThrowingStyle.Rotational) {
                        let zone: Int32 = this.EvaluateRotationalZone(dist, isImmersiveAxe);
                        if zone == 0 {
                            color = new HDRColor(1.0, 0.88, 0.25, 0.95);
                            hintStr = "(50/50)";
                        } else if zone == 1 {
                            color = new HDRColor(0.35, 0.92, 1.0, 0.95);
                            hintStr = ru ? "(ЛЕЗВИЕ)" : "(BLADE)";
                        } else {
                            color = new HDRColor(1.0, 0.58, 0.18, 0.95);
                            hintStr = ru ? "(РУКОЯТЬ)" : "(HANDLE)";
                        }
                    } else if Equals(style, EThrowingStyle.ExtendedNoSpin) {
                        if cfg.noSpinEnableStaminaCost && cfg.noSpinStaminaCostPct > 0 && !RPGManager.HasStatFlag(player, gamedataStatType.CanIgnoreStamina) {
                            let curStam: Float = GameInstance.GetStatPoolsSystem(game).GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Stamina, true);
                            if curStam < Cast<Float>(cfg.noSpinStaminaCostPct) {
                                color = new HDRColor(1.0, 0.25, 0.25, 0.95);
                                hintStr = ru ? "(МАЛО ВЫНОСЛ.)" : "(LOW STAMINA)";
                            }
                        }
                    }
                }
                this.m_crosshairContainer.TT_UpdateRangefinder(distStr, hintStr, color);
            } else {
                this.m_crosshairContainer.TT_HideRangefinder();
            }
        }

        let nextCb = new TTRangefinderTickCallback();
        nextCb.sys = this;
        nextCb.player = player;
        nextCb.token = token;
        // Реальные 0.06 с (не зависит от ThrowingSlowMo), чтобы дальномер был отзывчивым и в слоу-мо
        GameInstance.GetDelaySystem(game).DelayCallback(nextCb, 0.06, false);
    }

    public func IsAntiDodgeStyle(style: EThrowingStyle) -> Bool {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableAntiDodge || cfg.antiDodgeReductionPct <= 0 {
            return false;
        }
        if Equals(style, EThrowingStyle.HalfSpin) {
            return cfg.antiDodgeHalfSpin;
        }
        if Equals(style, EThrowingStyle.ExtendedNoSpin) {
            return cfg.antiDodgeNoSpinPlus;
        }
        if Equals(style, EThrowingStyle.Rotational) {
            return cfg.antiDodgeRotational;
        }
        return cfg.antiDodgeStandard;
    }

    public func RollAntiDodgeSuppress() -> Bool {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableAntiDodge || cfg.antiDodgeReductionPct <= 0 {
            return false;
        }
        if cfg.antiDodgeReductionPct >= 100 {
            return true;
        }
        return RandRange(0, 100) < cfg.antiDodgeReductionPct;
    }

    public func BeginThrowAntiDodge(game: GameInstance, style: EThrowingStyle) -> Bool {
        let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
        if !this.IsAntiDodgeStyle(style) {
            this.m_antiDodgeSuppressActive = false;
            this.m_antiDodgeUntilTime = 0.0;
            return false;
        }
        // Если кубик уже брошен для этого же броска (< 0.25 с назад), используем тот же исход
        if (now - this.m_antiDodgeThrowRollTime) >= 0.0 && (now - this.m_antiDodgeThrowRollTime) < 0.25 {
            this.m_antiDodgeUntilTime = now + 1.5;
            return this.m_antiDodgeSuppressActive;
        }
        let suppress: Bool = this.RollAntiDodgeSuppress();
        this.m_antiDodgeThrowRollTime = now;
        this.m_antiDodgeUntilTime = now + 1.5;
        this.m_antiDodgeSuppressActive = suppress;
        return suppress;
    }

    public func ClearAimAntiDodge() -> Void {
        this.m_aimAntiDodgeUntilTime = 0.0;
        this.m_aimAntiDodgeSuppress = false;
    }

    public func IsActiveAntiDodgeAim(player: ref<PlayerPuppet>) -> Bool {
        if !IsDefined(player) {
            return false;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableAntiDodge || cfg.antiDodgeReductionPct <= 0 {
            return false;
        }
        let weapon: ref<WeaponObject> = GameObject.GetActiveWeapon(player);
        if !IsDefined(weapon) || !this.IsKnifeWeapon(weapon) {
            return false;
        }
        return this.IsAntiDodgeStyle(this.GetActiveStyle(player, weapon));
    }

    public func RollAimAntiDodge(game: GameInstance, targetId: EntityID) -> Bool {
        let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
        if targetId == this.m_aimAntiDodgeTargetId && now <= this.m_aimAntiDodgeUntilTime {
            return this.m_aimAntiDodgeSuppress;
        }
        let suppress: Bool = this.RollAntiDodgeSuppress();
        this.m_aimAntiDodgeTargetId = targetId;
        this.m_aimAntiDodgeUntilTime = now + 2.5;
        this.m_aimAntiDodgeSuppress = suppress;
        return suppress;
    }

    public func ShouldSuppressEnemyDodgeNow(game: GameInstance) -> Bool {
        let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(game));
        if this.m_antiDodgeSuppressActive && now <= this.m_antiDodgeUntilTime {
            return true;
        }
        if this.m_aimAntiDodgeSuppress && now <= this.m_aimAntiDodgeUntilTime {
            return true;
        }
        return false;
    }

    public func IsHitAntiDodgeSuppressed(hitEvent: ref<gameHitEvent>) -> Bool {
        if !IsDefined(hitEvent) || !IsDefined(hitEvent.attackData) {
            return false;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableAntiDodge || cfg.antiDodgeReductionPct <= 0 {
            return false;
        }
        let proj = hitEvent.attackData.GetSource() as MeleeProjectile;
        if !IsDefined(proj) {
            proj = this.FindProjectileForWeapon(hitEvent.attackData.GetWeapon());
        }
        if IsDefined(proj) {
            return proj.m_ttAntiDodgeSuppress;
        }
        if IsDefined(hitEvent.target) {
            return this.ShouldSuppressEnemyDodgeNow(hitEvent.target.GetGame());
        }
        return false;
    }

    public func RegisterPlayerProjectile(proj: ref<MeleeProjectile>) -> Void {
        if !IsDefined(proj) {
            return;
        }
        // Храним до 6 последних брошенных игроком снарядов (для 100% надёжного поиска в DamageSystem.ModifyHitData)
        let pid: EntityID = proj.GetEntityID();
        let i: Int32 = ArraySize(this.m_recentProjectiles) - 1;
        while i >= 0 {
            let p: ref<MeleeProjectile> = this.m_recentProjectiles[i];
            if !IsDefined(p) || p.GetEntityID() == pid {
                ArrayErase(this.m_recentProjectiles, i);
            }
            i -= 1;
        }
        ArrayPush(this.m_recentProjectiles, proj);
        while ArraySize(this.m_recentProjectiles) > 6 {
            ArrayErase(this.m_recentProjectiles, 0);
        }
    }

    public func FindProjectileForWeapon(weapon: wref<WeaponObject>) -> ref<MeleeProjectile> {
        let i: Int32 = ArraySize(this.m_recentProjectiles) - 1;
        if IsDefined(weapon) {
            let wid: EntityID = weapon.GetEntityID();
            while i >= 0 {
                let p: ref<MeleeProjectile> = this.m_recentProjectiles[i];
                if IsDefined(p) && IsDefined(p.TT_GetWeapon()) && p.TT_GetWeapon().GetEntityID() == wid {
                    return p;
                }
                i -= 1;
            }
        }
        // Запасной вариант: самый последний брошенный игроком снаряд
        let lastIdx: Int32 = ArraySize(this.m_recentProjectiles) - 1;
        while lastIdx >= 0 {
            let p: ref<MeleeProjectile> = this.m_recentProjectiles[lastIdx];
            if IsDefined(p) {
                return p;
            }
            lastIdx -= 1;
        }
        return null;
    }

    private func OnAttach() -> Void {
        ModSettings.RegisterListenerToModifications(this);
    }

    private func OnDetach() -> Void {
        ModSettings.UnregisterListenerToModifications(this);
    }

    public func OnModSettingsChange() -> Void {
        this.RefreshHudLabel();
    }

    public static func Get(game: GameInstance) -> ref<ThrowingTechSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"ThrowingTechniques.ThrowingTechSystem") as ThrowingTechSystem;
    }

    public func GetConfig() -> ref<ThrowingTechConfig> {
        return new ThrowingTechConfig();
    }

    public func RegisterWeaponRoster(roster: wref<WeaponRosterGameController>) -> Void {
        this.m_weaponRoster = roster;
        if IsDefined(this.m_weaponRoster) {
            this.m_weaponRoster.TT_RefreshStyleLabel();
        }
    }

    public func RefreshHudLabel() -> Void {
        if IsDefined(this.m_weaponRoster) {
            this.m_weaponRoster.TT_RefreshStyleLabel();
        }
    }

    // Проверка открытия рикошета: строго ранг «Легенда» (Хладнокровие 20) + включённые тумблеры + нож
    public func CanUseRicochet(player: ref<PlayerPuppet>, weapon: wref<WeaponObject>) -> Bool {
        if !IsDefined(player) || !this.IsKnifeWeapon(weapon) {
            return false;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled || !cfg.enableRicochet {
            return false;
        }
        let devData: ref<PlayerDevelopmentData> = PlayerDevelopmentSystem.GetData(player);
        if !IsDefined(devData) {
            return false;
        }
        return devData.GetAttributePoints(gamedataAttributeDataType.CoolAttributeData) >= 20;
    }

    // Временные статы для штатного 3D-превью рикошета движка (weaponPreview / ricochet)
    public func EnableNativeRicochetPreview(player: ref<PlayerPuppet>, weapon: ref<WeaponObject>) -> Void {
        if !IsDefined(player) || !IsDefined(weapon) {
            return;
        }
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.ricochetShowPreview || !this.CanUseRicochet(player, weapon) {
            this.DisableNativeRicochetPreview(player, weapon);
            return;
        }

        let game: GameInstance = player.GetGame();
        let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
        if !IsDefined(ss) {
            return;
        }

        if !this.m_previewModsApplied {
            ArrayClear(this.m_previewWeaponMods);
            this.m_previewWeaponID = Cast<StatsObjectID>(weapon.GetEntityID());
            this.m_previewPlayerID = Cast<StatsObjectID>(player.GetEntityID());

            let mCount: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.RicochetCount, gameStatModifierType.Additive, 1.0);
            let mChance: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.RicochetChance, gameStatModifierType.Additive, 1.0);
            let mMinAng: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.RicochetMinAngle, gameStatModifierType.Additive, 0.0);
            let mMaxAng: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.RicochetMaxAngle, gameStatModifierType.Additive, Cast<Float>(cfg.ricochetMaxAngle));
            let mSearch: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.RicochetTargetSearchAngle, gameStatModifierType.Additive, cfg.ricochetMagnetism ? 18.0 : 0.0);

            ss.AddModifier(this.m_previewWeaponID, mCount);
            ss.AddModifier(this.m_previewWeaponID, mChance);
            ss.AddModifier(this.m_previewWeaponID, mMinAng);
            ss.AddModifier(this.m_previewWeaponID, mMaxAng);
            ss.AddModifier(this.m_previewWeaponID, mSearch);

            ArrayPush(this.m_previewWeaponMods, mCount);
            ArrayPush(this.m_previewWeaponMods, mChance);
            ArrayPush(this.m_previewWeaponMods, mMinAng);
            ArrayPush(this.m_previewWeaponMods, mMaxAng);
            ArrayPush(this.m_previewWeaponMods, mSearch);

            this.m_previewPlayerMod = RPGManager.CreateStatModifier(gamedataStatType.CanSeeRicochetVisuals, gameStatModifierType.Additive, 1.0);
            ss.AddModifier(this.m_previewPlayerID, this.m_previewPlayerMod);
            this.m_previewModsApplied = true;
        }

        let atk: ref<IAttack> = weapon.GetCurrentAttack();
        if IsDefined(atk) {
            atk.SetPreviewActive(true);
        }
    }

    public func DisableNativeRicochetPreview(player: ref<PlayerPuppet>, weapon: ref<WeaponObject>) -> Void {
        if IsDefined(weapon) {
            let atk: ref<IAttack> = weapon.GetCurrentAttack();
            if IsDefined(atk) {
                atk.SetPreviewActive(false);
            }
        }
        if this.m_previewModsApplied {
            let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(this.GetGameInstance());
            if IsDefined(ss) {
                let i: Int32 = 0;
                while i < ArraySize(this.m_previewWeaponMods) {
                    ss.RemoveModifier(this.m_previewWeaponID, this.m_previewWeaponMods[i]);
                    i += 1;
                }
                if IsDefined(this.m_previewPlayerMod) {
                    ss.RemoveModifier(this.m_previewPlayerID, this.m_previewPlayerMod);
                }
            }
            ArrayClear(this.m_previewWeaponMods);
            this.m_previewPlayerMod = null;
            this.m_previewModsApplied = false;
        }
    }

    // Поиск ближайшего живого врага в узком конусе (~18°) вдоль направления отскока (для опции подмагничивания)
    public func FindRicochetMagnetTarget(player: ref<PlayerPuppet>, origin: Vector4, dir: Vector4, maxDist: Float, out targetPos: Vector4) -> Bool {
        if !IsDefined(player) {
            return false;
        }
        let game: GameInstance = player.GetGame();
        let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(game);
        if !IsDefined(ts) {
            return false;
        }
        let q: TargetSearchQuery = TSQ_NPC();
        q.testedSet = TargetingSet.Complete;
        q.maxDistance = 45.0;
        q.ignoreInstigator = true;

        let parts: array<TS_TargetPartInfo>;
        ts.GetTargetParts(player, q, parts);

        let bestDot: Float = 0.945; // ~19° конус
        let found: Bool = false;
        let i: Int32 = 0;
        while i < ArraySize(parts) {
            let comp: wref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
            if IsDefined(comp) {
                let npc = comp.GetEntity() as NPCPuppet;
                if IsDefined(npc) && !npc.IsDead() && !npc.IsCrowd() && !ScriptedPuppet.IsFriendlyTowardsPlayer(npc) {
                    let npcPos: Vector4 = npc.GetWorldPosition();
                    npcPos.Z += 1.35;
                    let toNpc: Vector4 = npcPos - origin;
                    let dist: Float = Vector4.Length(toNpc);
                    if dist > 0.4 && dist <= maxDist {
                        let dot: Float = Vector4.Dot(Vector4.Normalize(toNpc), dir);
                        if dot > bestDot {
                            let losHit: TraceResult;
                            let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(game);
                            let blocked: Bool = false;
                            if IsDefined(sqs) {
                                if sqs.SyncRaycastByCollisionGroup(origin + dir * 0.08, npcPos, n"Static", losHit, false, false) && TraceResult.IsValid(losHit) {
                                    let wallD: Float = Vector4.Distance(origin, Vector4.Vector3To4(losHit.position));
                                    if wallD < (dist - 0.35) {
                                        blocked = true;
                                    }
                                }
                            }
                            if !blocked {
                                bestDot = dot;
                                targetPos = npcPos;
                                found = true;
                            }
                        }
                    }
                }
            }
            i += 1;
        }
        return found;
    }

    public func IsKnifeItemData(itemData: wref<gameItemData>) -> Bool {
        return IsDefined(itemData)
            && itemData.HasTag(n"Throwable")
            && Equals(itemData.GetItemType(), gamedataItemType.Wea_Knife);
    }

    public func IsKnifeWeapon(weapon: wref<WeaponObject>) -> Bool {
        if !IsDefined(weapon) || !weapon.WeaponHasTag(n"Throwable") {
            return false;
        }
        return this.IsKnifeItemData(weapon.GetItemData());
    }

    public func IsAxeWeapon(weapon: wref<WeaponObject>) -> Bool {
        if !IsDefined(weapon) || !weapon.WeaponHasTag(n"Throwable") {
            return false;
        }
        let itemData: wref<gameItemData> = weapon.GetItemData();
        return IsDefined(itemData) && Equals(itemData.GetItemType(), gamedataItemType.Wea_Axe);
    }

    // Определяем индекс ячейки оружия (0, 1, 2) для переданного оружия или активного ножа в руках
    public func ResolveWeaponSlotIndex(player: ref<PlayerPuppet>, weapon: ref<WeaponObject>) -> Int32 {
        if !IsDefined(player) {
            return 0;
        }
        let targetWeapon: wref<WeaponObject> = weapon;
        if !IsDefined(targetWeapon) {
            targetWeapon = ScriptedPuppet.GetActiveWeapon(player);
        }
        if !IsDefined(targetWeapon) {
            return 0;
        }
        let eqData: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
        if IsDefined(eqData) {
            let idx: Int32 = eqData.GetSlotIndex(targetWeapon.GetItemID(), gamedataEquipmentArea.WeaponWheel);
            if idx >= 0 && idx <= 2 {
                return idx;
            }
        }
        return 0;
    }

    private func GetSlotFactName(slotIdx: Int32) -> CName {
        switch slotIdx {
            case 1:  return n"tt_slot1_style";
            case 2:  return n"tt_slot2_style";
            default: return n"tt_slot0_style";
        }
    }

    public func GetCoolLevel(player: ref<PlayerPuppet>) -> Int32 {
        if !IsDefined(player) {
            return 0;
        }
        let devData: ref<PlayerDevelopmentData> = PlayerDevelopmentSystem.GetData(player);
        if !IsDefined(devData) {
            return 0;
        }
        return devData.GetAttributePoints(gamedataAttributeDataType.CoolAttributeData);
    }

    public func GetCoolTier(player: ref<PlayerPuppet>) -> ECoolMasteryTier {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.scaleWithCool || !IsDefined(player) {
            return ECoolMasteryTier.Pro;
        }
        let cool: Int32 = this.GetCoolLevel(player);
        if cool >= 20 { return ECoolMasteryTier.Legend; }
        if cool >= 15 { return ECoolMasteryTier.Phenom; }
        if cool >= 9  { return ECoolMasteryTier.Pro; }
        return ECoolMasteryTier.Novice;
    }

    public func GetCoolStatusLine(player: ref<PlayerPuppet>, tier: ECoolMasteryTier, verbose: Bool) -> String {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.scaleWithCool {
            return "";
        }
        let ru: Bool = this.IsRussianUI();
        let cool: Int32 = this.GetCoolLevel(player);
        let rankTag: String = this.GetTierTag(tier);
        if verbose {
            return (ru ? "Текущий уровень Хладнокровия: " : "Current Cool Level: ") + IntToString(cool) + " (" + rankTag + ")";
        }
        return (ru ? "Хладнокровие: " : "Cool: ") + IntToString(cool) + " (" + rankTag + ")";
    }

    public func IsRussianUI() -> Bool {
        let us: ref<UserSettings> = GameInstance.GetSettingsSystem(this.GetGameInstance());
        if IsDefined(us) {
            let v: ref<ConfigVarListName> = us.GetVar(n"/language", n"OnScreen") as ConfigVarListName;
            if IsDefined(v) {
                return Equals(v.GetValue(), n"ru-ru");
            }
        }
        return false;
    }

    public func GetTierTag(tier: ECoolMasteryTier) -> String {
        let ru: Bool = this.IsRussianUI();
        switch tier {
            case ECoolMasteryTier.Novice: return ru ? "НОВИЧОК" : "NOVICE";
            case ECoolMasteryTier.Pro:    return ru ? "ПРОФИ" : "PRO";
            case ECoolMasteryTier.Phenom: return ru ? "ФЕНОМЕН" : "PHENOM";
            case ECoolMasteryTier.Legend: return ru ? "ЛЕГЕНДА" : "LEGEND";
        }
    }

    // --- Параметры «Полуоборота» ---
    public func GetHalfSpinMaxDist(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.halfSpinMaxDist;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v -= 1.5; break;
                case ECoolMasteryTier.Phenom: v += 1.0; break;
                case ECoolMasteryTier.Legend: v += 2.0; break;
                default: break;
            }
        }
        return ClampF(v, 1.5, 25.0);
    }

    public func GetHalfSpinCooldownMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.halfSpinCooldownMult;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v += 1.0; break;
                case ECoolMasteryTier.Phenom: v -= 0.5; break;
                case ECoolMasteryTier.Legend: v -= 1.0; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 10.0);
    }

    public func GetHalfSpinBossMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.halfSpinBossMult;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v -= 1.0; break;
                case ECoolMasteryTier.Phenom: v += 0.5; break;
                case ECoolMasteryTier.Legend: v += 1.0; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 10.0);
    }

    public func GetHalfSpinAlertDelay() -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        return ClampF(cfg.halfSpinAlertDelay, 0.0, 10.0);
    }

    // --- Параметры «Вращательного метания» ---
    public func GetRotationalRangeMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.rotationalRangeMult;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v *= 0.75; break;
                case ECoolMasteryTier.Phenom: v *= 1.10; break;
                case ECoolMasteryTier.Legend: v *= 1.25; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 6.0);
    }

    public func GetRotationalPrimaryChance(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = Cast<Float>(cfg.rotationalPrimaryChance) / 100.0;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v -= 0.15; break;
                case ECoolMasteryTier.Phenom: v += 0.05; break;
                case ECoolMasteryTier.Legend: v += 0.10; break;
                default: break;
            }
        }
        return ClampF(v, 0.50, 1.0);
    }

    public func GetRotationalCooldownMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.rotationalCooldownMult;
        if cfg.scaleWithCool && Equals(tier, ECoolMasteryTier.Novice) {
            v += 0.5;
        }
        return ClampF(v, 1.0, 8.0);
    }

    public func GetRotationalStunDurationForNPC(npc: ref<NPCPuppet>, tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();

        // 1) Боссы и киберпсихи: строго короткий шок (по умолчанию 1.0–1.5 с на Профи)
        if IsDefined(npc) && (npc.IsBoss() || npc.IsCharacterCyberpsycho()) {
            let bossBase: Float = cfg.rotationalBossStunSec;
            if cfg.scaleWithCool {
                switch tier {
                    case ECoolMasteryTier.Novice: bossBase -= 0.30; break;
                    case ECoolMasteryTier.Phenom: bossBase += 0.10; break;
                    case ECoolMasteryTier.Legend: bossBase += 0.15; break;
                    default: break;
                }
            }
            let bMin: Float = ClampF(bossBase - 0.25, 0.4, 2.5);
            let bMax: Float = ClampF(bossBase + 0.25, 0.7, 3.0);
            // С авто-балансом на рекомендуемых параметрах не превышает 1.5 с у боссов
            if cfg.scaleWithCool && cfg.rotationalBossStunSec <= 1.25 {
                bMax = MinF(bMax, 1.5);
            }
            return RandRangeF(bMin, MaxF(bMin, bMax));
        }

        // Базовая длительность для обычных врагов
        let baseSec: Float = cfg.rotationalStunSec;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: baseSec -= 1.25; break;
                case ECoolMasteryTier.Phenom: baseSec += 0.75; break;
                case ECoolMasteryTier.Legend: baseSec += 1.25; break;
                default: break;
            }
        }
        let nMin: Float = ClampF(baseSec - 0.5, 0.8, 12.0);
        let nMax: Float = ClampF(baseSec + 0.5, 1.2, 15.0);

        // 2) Сильные враги (элита, офицеры, Макс-Так): значительно короче (по умолч. 55%)
        if IsDefined(npc) {
            let rarity: gamedataNPCRarity = npc.GetNPCRarity();
            if Equals(rarity, gamedataNPCRarity.Elite)
                || Equals(rarity, gamedataNPCRarity.Officer)
                || Equals(rarity, gamedataNPCRarity.MaxTac) {
                let mult: Float = ClampF(Cast<Float>(cfg.rotationalStrongStunPct) / 100.0, 0.20, 1.0);
                return RandRangeF(MaxF(0.6, nMin * mult), MaxF(0.9, nMax * mult));
            }
        }

        // 3) Обычные враги
        return RandRangeF(nMin, nMax);
    }

    // --- Параметры «Безоборотки+» ---
    public func GetNoSpinRangeMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.noSpinRangeMult;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v *= 0.75; break;
                case ECoolMasteryTier.Phenom: v *= 1.10; break;
                case ECoolMasteryTier.Legend: v *= 1.25; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 6.0);
    }

    public func GetNoSpinCooldownMult(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.noSpinCooldownMult;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v += 1.5; break;
                case ECoolMasteryTier.Phenom: v -= 0.5; break;
                case ECoolMasteryTier.Legend: v -= 1.0; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 12.0);
    }

    // Точная стоимость «Рывка» (Dash) у конкретного игрока (1-в-1 с формулой движка locomotionTransitions.script)
    public func GetPlayerDashStaminaCost(player: ref<PlayerPuppet>) -> Float {
        if !IsDefined(player) {
            return 0.0;
        }
        if RPGManager.HasStatFlag(player, gamedataStatType.IsDodgeStaminaFree) {
            return 0.0;
        }
        let cost: Float = PlayerStaminaHelpers.GetDodgeStaminaCost();
        let red: Float = GameInstance.GetStatsSystem(player.GetGame()).GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.DodgeStaminaCostReduction);
        if red > 0.0 {
            cost *= MaxF(0.0, 1.0 - red);
        }
        return MaxF(0.0, cost);
    }

    public func IsStyleEnabled(style: EThrowingStyle) -> Bool {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled {
            return Equals(style, EThrowingStyle.Standard);
        }
        switch style {
            case EThrowingStyle.Standard:       return true;
            case EThrowingStyle.HalfSpin:       return cfg.enableHalfSpin;
            case EThrowingStyle.Rotational:     return cfg.enableRotational;
            case EThrowingStyle.ExtendedNoSpin: return cfg.enableExtendedNoSpin;
        }
    }

    public func HasAnyCustomEnabled() -> Bool {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        return cfg.enabled && (cfg.enableHalfSpin || cfg.enableRotational || cfg.enableExtendedNoSpin);
    }

    public func GetStyleForSlot(slotIdx: Int32) -> EThrowingStyle {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.enabled {
            return EThrowingStyle.Standard;
        }
        let fact: CName = this.GetSlotFactName(slotIdx);
        let raw: Int32 = GameInstance.GetQuestsSystem(this.GetGameInstance()).GetFact(fact);
        let style: EThrowingStyle = IntEnum<EThrowingStyle>(raw);
        if !this.IsStyleEnabled(style) {
            return EThrowingStyle.Standard;
        }
        return style;
    }

    public func GetActiveStyle(player: ref<PlayerPuppet>, weapon: ref<WeaponObject>) -> EThrowingStyle {
        let slotIdx: Int32 = this.ResolveWeaponSlotIndex(player, weapon);
        return this.GetStyleForSlot(slotIdx);
    }

    public func SetStyleForSlot(slotIdx: Int32, style: EThrowingStyle) -> Void {
        if !this.IsStyleEnabled(style) {
            style = EThrowingStyle.Standard;
        }
        let fact: CName = this.GetSlotFactName(slotIdx);
        GameInstance.GetQuestsSystem(this.GetGameInstance()).SetFact(fact, EnumInt(style));
        this.RefreshHudLabel();
    }

    public func CycleStyleForSlot(slotIdx: Int32, dir: Int32, player: ref<PlayerPuppet>) -> EThrowingStyle {
        if !this.HasAnyCustomEnabled() {
            return EThrowingStyle.Standard;
        }
        let current: Int32 = EnumInt(this.GetStyleForSlot(slotIdx));
        let delta: Int32 = dir >= 0 ? 1 : -1;
        let step: Int32 = 1;
        while step <= 4 {
            let nextIdx: Int32 = (current + delta * step + 8) % 4;
            let candidate: EThrowingStyle = IntEnum<EThrowingStyle>(nextIdx);
            if this.IsStyleEnabled(candidate) {
                this.SetStyleForSlot(slotIdx, candidate);
                if IsDefined(player) {
                    this.PlayStyleSwitchFeedback(player);
                }
                return candidate;
            }
            step += 1;
        }
        return EThrowingStyle.Standard;
    }

    public func CycleActiveStyle(player: ref<PlayerPuppet>) -> EThrowingStyle {
        let slotIdx: Int32 = this.ResolveWeaponSlotIndex(player, null);
        return this.CycleStyleForSlot(slotIdx, 1, player);
    }

    public func GetVisualSpinMetersPerRev(isAxe: Bool) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = isAxe ? cfg.axeSpinMetersPerRev : cfg.rotationalSpinMetersPerRev;
        return ClampF(v, 1.0, 10.0);
    }

    public func GetRuleSpinMetersPerRev(isAxe: Bool) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if cfg.rotationalSpinAffectsRules {
            return this.GetVisualSpinMetersPerRev(isAxe);
        }
        return 2.0;
    }

    // Единый расчёт зоны для Вращательного стиля / Иммерсивного топора (и для физики, и для Глазомера):
    // 0 = стык 50/50, 1 = ЛЕЗВИЕ (нечётные полушаги), 2 = РУКОЯТЬ (чётные полушаги)
    public func EvaluateRotationalZone(hitDist: Float, isAxe: Bool) -> Int32 {
        let halfStep: Float = MaxF(0.25, this.GetRuleSpinMetersPerRev(isAxe) * 0.5);
        let units: Float = hitDist / halfStep;
        let frac: Float = units - Cast<Float>(FloorF(units));
        if units >= 0.4 && AbsF(frac - 0.5) <= 0.1 {
            return 0;
        }
        let nearestInt: Int32 = RoundMath(units);
        if nearestInt <= 1 || (nearestInt % 2) == 1 {
            return 1;
        }
        return 2;
    }

    public func RollRotationalButtHit(hitDist: Float, tier: ECoolMasteryTier, isAxe: Bool) -> Bool {
        let primaryChance: Float = this.GetRotationalPrimaryChance(tier);
        let zone: Int32 = this.EvaluateRotationalZone(hitDist, isAxe);
        let tipChance: Float = primaryChance;
        if zone == 0 {
            tipChance = 0.50;
        } else if zone == 1 {
            tipChance = primaryChance;
        } else {
            tipChance = 1.0 - primaryChance;
        }
        return RandF() > tipChance;
    }

    public func GetStyleColor(style: EThrowingStyle) -> HDRColor {
        switch style {
            case EThrowingStyle.HalfSpin:       return new HDRColor(1.0, 0.38, 0.25, 0.98);
            case EThrowingStyle.Rotational:     return new HDRColor(0.32, 0.92, 1.0, 0.98);
            case EThrowingStyle.ExtendedNoSpin: return new HDRColor(1.0, 0.85, 0.25, 0.98);
            default:                            return new HDRColor(0.78, 0.85, 0.90, 0.80);
        }
    }

    public func GetStyleHudTag(style: EThrowingStyle, tier: ECoolMasteryTier) -> String {
        let ru: Bool = this.IsRussianUI();
        switch style {
            case EThrowingStyle.HalfSpin:
                return (ru ? "ПОЛУОБОРОТ (<= " : "HALF-SPIN (<= ") + FloatToStringPrec(this.GetHalfSpinMaxDist(tier), 1) + (ru ? " м)" : " m)");
            case EThrowingStyle.Rotational:
                return (ru ? "ВРАЩАТЕЛЬНОЕ (x" : "ROTATIONAL (x") + FloatToStringPrec(this.GetRotationalRangeMult(tier), 1) + ")";
            case EThrowingStyle.ExtendedNoSpin:
                return (ru ? "БЕЗОБОРОТКА+ (x" : "NO-SPIN+ (x") + FloatToStringPrec(this.GetNoSpinRangeMult(tier), 1) + ")";
            default:
                return ru ? "БЕЗОБОРОТКА" : "NO-SPIN";
        }
    }

    public func GetStyleShortDesc(style: EThrowingStyle, tier: ECoolMasteryTier) -> String {
        let ru: Bool = this.IsRussianUI();
        switch style {
            case EThrowingStyle.HalfSpin:
                if ru {
                    return "До " + FloatToStringPrec(this.GetHalfSpinMaxDist(tier), 1) + " м: ваншот / x" + FloatToStringPrec(this.GetHalfSpinBossMult(tier), 1) + " боссам | откат x" + FloatToStringPrec(this.GetHalfSpinCooldownMult(tier), 1);
                }
                return "Up to " + FloatToStringPrec(this.GetHalfSpinMaxDist(tier), 1) + " m: 1-shot / x" + FloatToStringPrec(this.GetHalfSpinBossMult(tier), 1) + " bosses | cd x" + FloatToStringPrec(this.GetHalfSpinCooldownMult(tier), 1);
            case EThrowingStyle.Rotational:
                let spinM: String = FloatToStringPrec(this.GetRuleSpinMetersPerRev(false), 1);
                if ru {
                    return "Дальн. x" + FloatToStringPrec(this.GetRotationalRangeMult(tier), 1) + " | 1 об./" + spinM + "м | остриё/шок " + IntToString(RoundMath(this.GetRotationalPrimaryChance(tier) * 100.0)) + "%";
                }
                return "Range x" + FloatToStringPrec(this.GetRotationalRangeMult(tier), 1) + " | 1 spin/" + spinM + "m | blade/stun " + IntToString(RoundMath(this.GetRotationalPrimaryChance(tier) * 100.0)) + "%";
            case EThrowingStyle.ExtendedNoSpin:
                if ru {
                    return "Дальн. x" + FloatToStringPrec(this.GetNoSpinRangeMult(tier), 1) + " | откат x" + FloatToStringPrec(this.GetNoSpinCooldownMult(tier), 1);
                }
                return "Range x" + FloatToStringPrec(this.GetNoSpinRangeMult(tier), 1) + " | cd x" + FloatToStringPrec(this.GetNoSpinCooldownMult(tier), 1);
            default:
                return ru ? "Стандартный бросок и откат игры" : "Vanilla throw distance & cooldown";
        }
    }

    public func GetLocomotionMalfunctionID() -> TweakDBID {
        if IsDefined(TweakDBInterface.GetStatusEffectRecord(t"BaseStatusEffect.LocomotionMalfunction")) {
            return t"BaseStatusEffect.LocomotionMalfunction";
        }
        if IsDefined(TweakDBInterface.GetStatusEffectRecord(t"BaseStatusEffect.LocomotionMalfunctionLevel2")) {
            return t"BaseStatusEffect.LocomotionMalfunctionLevel2";
        }
        if IsDefined(TweakDBInterface.GetStatusEffectRecord(t"BaseStatusEffect.LocomotionMalfunctionLevel1")) {
            return t"BaseStatusEffect.LocomotionMalfunctionLevel1";
        }
        if IsDefined(TweakDBInterface.GetStatusEffectRecord(t"BaseStatusEffect.LocomotionMalfunctionLevel4Passive")) {
            return t"BaseStatusEffect.LocomotionMalfunctionLevel4Passive";
        }
        return t"BaseStatusEffect.CrippledLegLeft";
    }
}

// ============================================================================
// 4. Таймеры задержки: шок от удара рукоятью, тревога после падения и реакция на дальние броски
// ============================================================================

@addField(NPCPuppet)
public let m_ttLongRangeHitCount: Int32;

@addField(NPCPuppet)
public let m_ttLastThrowOrigin: Vector4;

@addField(NPCPuppet)
public let m_ttEscalateScheduled: Bool;

public class TTLongRangeAlertHelper {
    // Универсальная проверка потенциального врага с учётом тумблера reactNeutralGangsAndPatrols.
    // Исключает мирных прохожих, детей, торговцев и союзников Ви!
    public static func IsPotentialEnemy(npc: ref<NPCPuppet>, includeNeutralAndPatrols: Bool) -> Bool {
        if !IsDefined(npc) || npc.IsCharacterChildren() || npc.IsVendor() || ScriptedPuppet.IsFriendlyTowardsPlayer(npc) {
            return false;
        }
        if !includeNeutralAndPatrols {
            // Строгий режим (для деликатных заданий): только уже враждебные/агрессивные враги (не трогаем нейтральных и патрули)
            return !npc.IsCrowd() && (npc.IsHostile() || npc.IsAggressive());
        }
        // Универсальный режим: все потенциальные враги (красные, жёлтые, голубые треугольники —
        // банды, патрули Баргеста в Пёсьем городе, NCPD, охрана, корпораты, наёмники, миссионные враги).
        // Важно: патрули NCPD и Баргеста (IsPrevention / IsCharacterPolice) часто имеют IsCrowd() == true!
        if npc.IsHostile() || npc.IsAggressive() || npc.IsPrevention() || npc.IsCharacterPolice() || npc.IsCharacterGanger() {
            return true;
        }
        return npc.IsEnemy();
    }

    private static func ContainsNPC(list: array<ref<NPCPuppet>>, candidate: ref<NPCPuppet>) -> Bool {
        let candID: EntityID = candidate.GetEntityID();
        let i: Int32 = 0;
        while i < ArraySize(list) {
            if list[i].GetEntityID() == candID {
                return true;
            }
            i += 1;
        }
        return false;
    }

    // Комбинированный поиск союзников: штатный Combat squad + любые потенциальные враги рядом (если включено в настройках)
    public static func FindNearbyAllies(centerNpc: ref<NPCPuppet>, player: ref<PlayerPuppet>, centerPos: Vector4, radius: Float, includeNeutralAndPatrols: Bool) -> array<ref<NPCPuppet>> {
        let result: array<ref<NPCPuppet>>;
        if radius <= 0.1 || !IsDefined(centerNpc) || !IsDefined(player) {
            return result;
        }
        let radSq: Float = radius * radius;

        // 1) Боевой отряд (миссионные враги и активные группы)
        let squadMembers: array<wref<Entity>>;
        if AISquadHelper.GetSquadmates(centerNpc, squadMembers) {
            let s: Int32 = 0;
            while s < ArraySize(squadMembers) {
                let ally = squadMembers[s] as NPCPuppet;
                if IsDefined(ally) && ally != centerNpc && !ally.IsDead() && !ScriptedPuppet.IsDefeated(ally)
                    && TTLongRangeAlertHelper.IsPotentialEnemy(ally, includeNeutralAndPatrols)
                {
                    if Vector4.DistanceSquared(ally.GetWorldPosition(), centerPos) <= radSq {
                        if !TTLongRangeAlertHelper.ContainsNPC(result, ally) {
                            ArrayPush(result, ally);
                        }
                    }
                }
                s += 1;
            }
        }

        // 2) Уличные банды, патрули Пёсьего города (Баргест), NCPD и охрана (даже без Combat squad и с IsCrowd == true!)
        let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(player.GetGame());
        if IsDefined(ts) {
            let q: TargetSearchQuery;
            q.testedSet = TargetingSet.Complete;
            q.maxDistance = 85.0;
            q.ignoreInstigator = true;
            let parts: array<TS_TargetPartInfo>;
            ts.GetTargetParts(player, q, parts);

            let p: Int32 = 0;
            while p < ArraySize(parts) {
                let comp: wref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[p]);
                if IsDefined(comp) {
                    let ally = comp.GetEntity() as NPCPuppet;
                    if IsDefined(ally) && ally != centerNpc && !ally.IsDead() && !ScriptedPuppet.IsDefeated(ally)
                        && TTLongRangeAlertHelper.IsPotentialEnemy(ally, includeNeutralAndPatrols)
                    {
                        if Vector4.DistanceSquared(ally.GetWorldPosition(), centerPos) <= radSq {
                            let notEnemiesToEachOther: Bool = NotEquals(GameObject.GetAttitudeTowards(ally, centerNpc), EAIAttitude.AIA_Hostile);
                            if notEnemiesToEachOther && !TTLongRangeAlertHelper.ContainsNPC(result, ally) {
                                ArrayPush(result, ally);
                            }
                        }
                    }
                }
                p += 1;
            }
        }
        return result;
    }

    // Принудительный перевод в режим тревоги/поиска
    public static func ForceAlertState(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, makeHostile: Bool) -> Void {
        if !IsDefined(npc) || !IsDefined(player) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
            return;
        }
        if makeHostile && !npc.IsCharacterPolice() && !npc.IsPrevention() {
            GameObject.ChangeAttitudeToHostile(npc, player);
        }
        let hls: gamedataNPCHighLevelState = npc.GetHighLevelStateFromBlackboard();
        if Equals(hls, gamedataNPCHighLevelState.Relaxed) {
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Alerted);
        }
        NPCStatesComponent.AlertPuppet(npc);
    }

    // Команда осмотра/поворота к точке интереса (плавно, без обрыва анимации удара и workspot-телепорта!)
    public static func SendInvestigateCommand(npc: ref<NPCPuppet>, destPos: Vector4, facePos: Vector4, stopDist: Float, runToPoint: Bool) -> Void {
        if !IsDefined(npc) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
            return;
        }
        if Equals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat) {
            return;
        }
        // Не прерываем сидящего/опирающегося в workspot NPC жёсткой командой MoveTo, чтобы избежать рывка/телепорта
        if GameInstance.GetWorkspotSystem(npc.GetGame()).IsActorInWorkspot(npc) {
            return;
        }
        let aiComp: ref<AIHumanComponent> = npc.GetAIControllerComponent();
        if !IsDefined(aiComp) {
            return;
        }
        let destWP: WorldPosition;
        WorldPosition.SetVector4(destWP, destPos);
        let destSpec: AIPositionSpec;
        AIPositionSpec.SetWorldPosition(destSpec, destWP);

        let faceWP: WorldPosition;
        WorldPosition.SetVector4(faceWP, facePos);
        let faceSpec: AIPositionSpec;
        AIPositionSpec.SetWorldPosition(faceSpec, faceWP);

        let cmd = new AIMoveToCommand();
        cmd.movementTarget = destSpec;
        cmd.facingTarget = faceSpec;
        cmd.rotateEntityTowardsFacingTarget = true;
        cmd.ignoreNavigation = false;
        cmd.useStart = true;
        cmd.useStop = true;
        cmd.desiredDistanceFromTarget = stopDist;
        cmd.movementType = runToPoint ? moveMovementType.Run : moveMovementType.Walk;
        cmd.finishWhenDestinationReached = true;
        cmd.removeAfterCombat = true;
        cmd.ignoreInCombat = true;
        aiComp.SendCommand(cmd);
    }

    public static func AlertSquadAround(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, targetPos: Vector4, radius: Float, escalateCombat: Bool, includeNeutralAndPatrols: Bool, allowMoveCmd: Bool) -> Void {
        if radius <= 0.1 || !IsDefined(npc) || !IsDefined(player) {
            return;
        }
        let npcPos: Vector4 = npc.GetWorldPosition();
        let allies: array<ref<NPCPuppet>> = TTLongRangeAlertHelper.FindNearbyAllies(npc, player, npcPos, radius, includeNeutralAndPatrols);
        if ArraySize(allies) == 0 {
            return;
        }
        let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
        let invData: stimInvestigateData;
        invData.distrationPoint = targetPos;
        invData.attackInstigator = player;
        invData.attackInstigatorPosition = targetPos;
        invData.revealsInstigatorPosition = escalateCombat;

        let i: Int32 = 0;
        while i < ArraySize(allies) {
            let ally: ref<NPCPuppet> = allies[i];
            if escalateCombat {
                GameObject.ChangeAttitudeToHostile(ally, player);
                NPCPuppet.ChangeHighLevelState(ally, gamedataNPCHighLevelState.Combat);
                let allyTT: ref<TargetTrackerComponent> = ally.GetTargetTrackerComponent();
                if IsDefined(allyTT) {
                    allyTT.AddThreat(player, true, targetPos, 1.0, -1.0, false);
                }
                if IsDefined(broadcaster) {
                    broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.Combat, ally, invData);
                }
            } else {
                TTLongRangeAlertHelper.ForceAlertState(ally, player, true);
                if IsDefined(broadcaster) {
                    broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.ProjectileDistraction, ally, invData);
                }
                if allowMoveCmd {
                    let allyPos: Vector4 = ally.GetWorldPosition();
                    let toThrow: Vector4 = targetPos - allyPos;
                    toThrow.Z = 0.0;
                    let stepPos: Vector4 = allyPos;
                    let flatDist: Float = Vector4.Length(toThrow);
                    if flatDist > 1.5 {
                        let advance: Float = MinF(flatDist - 1.5, 10.0);
                        stepPos = allyPos + Vector4.Normalize(toThrow) * advance;
                    }
                    TTLongRangeAlertHelper.SendInvestigateCommand(ally, stepPos, targetPos, 1.5, true);
                }
            }
            i += 1;
        }
    }

    // Этап 1: Попадание «Вращательным» или «Безобороткой+» — враг 100% замечает откуда прилетело
    // и ищет ТОЛЬКО ОН ОДИН в течение graceSec (5 с). Напарников пока НЕ будим!
    public static func TriggerLongRangeReaction(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, throwPos: Vector4, squadRadius: Float, fromButtStunEnd: Bool) -> Void {
        if !IsDefined(npc) || !IsDefined(player) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
            return;
        }
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(npc.GetGame());
        let includeNeutral: Bool = true;
        let allowMove: Bool = true;
        let graceSec: Float = 5.0;
        let relocateDist: Float = 5.0;
        if IsDefined(sys) {
            let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
            if !cfg.enabled || !cfg.enableLongRangeAlert {
                return;
            }
            includeNeutral = cfg.reactNeutralGangsAndPatrols;
            allowMove = cfg.witnessMoveToBody;
            graceSec = cfg.longRangeGraceSec;
            relocateDist = cfg.longRangeRelocateDist;
            squadRadius = cfg.longRangeSquadRadius;
        }
        if !TTLongRangeAlertHelper.IsPotentialEnemy(npc, includeNeutral) {
            return;
        }

        npc.m_ttLongRangeHitCount += 1;
        npc.m_ttLastThrowOrigin = throwPos;

        // В обход модов зрения/скрытности: сам раненый враг 100% переходит в тревогу и направляется к точке броска!
        TTLongRangeAlertHelper.ForceAlertState(npc, player, true);

        let npcSense: ref<SenseComponent> = npc.GetSensesComponent();
        let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();

        let invData: stimInvestigateData;
        invData.distrationPoint = throwPos;
        invData.attackInstigator = player;
        invData.attackInstigatorPosition = throwPos;
        invData.revealsInstigatorPosition = false;

        if IsDefined(broadcaster) {
            broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.ProjectileDistraction, npc, invData);
            broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.SoundDistraction, npc, invData);
        }
        if IsDefined(npcSense) {
            npcSense.SetDetectionMultiplier(player.GetEntityID(), 3.0);
        }

        // Раненый враг уже получил ForceAlertState + ProjectileDistraction + SoundDistraction на throwPos:
        // родной ИИ сам естественно поворачивается и ищет точку броска без принудительного AIMoveToCommand (что исключает телепорт вперёд!).

        // Запускаем 5-секундный таймер общей тревоги (если враг не будет убит за это время — поднимет всех!)
        if graceSec > 0.05 && !npc.m_ttEscalateScheduled {
            npc.m_ttEscalateScheduled = true;
            let escCb = new TTLongRangeEscalateCallback();
            escCb.target = npc;
            escCb.player = player;
            escCb.throwPos = throwPos;
            escCb.squadRadius = squadRadius;
            escCb.relocateDist = relocateDist;
            GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(escCb, graceSec, true);
        }
    }

    // Этап 2: Прошло 5 секунд — если раненый враг НЕ был убит, включается ОБЩАЯ ТРЕВОГА (полное обнаружение/бой)!
    public static func TriggerGeneralAlarm(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, throwPos: Vector4, squadRadius: Float, relocateDist: Float) -> Void {
        if !IsDefined(npc) {
            return;
        }
        npc.m_ttEscalateScheduled = false;

        // Игрок успел добить или нейтрализовать врага за 5 секунд — стелс спасён, общая тревога НЕ поднимается!
        if !IsDefined(player) || player.IsDead() || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
            return;
        }

        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(npc.GetGame());
        let includeNeutral: Bool = true;
        let allowMove: Bool = true;
        if IsDefined(sys) {
            let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
            if !cfg.enabled || !cfg.enableLongRangeAlert || cfg.longRangeGraceSec <= 0.05 {
                return;
            }
            includeNeutral = cfg.reactNeutralGangsAndPatrols;
            allowMove = cfg.witnessMoveToBody;
            squadRadius = cfg.longRangeSquadRadius;
            relocateDist = cfg.longRangeRelocateDist;
        }

        let npcSense: ref<SenseComponent> = npc.GetSensesComponent();
        let isVisible: Bool = IsDefined(npcSense) && npcSense.IsAgentVisible(player);
        let playerNow: Vector4 = player.GetWorldPosition();
        let relocated: Bool = Vector4.Distance(playerNow, throwPos) >= relocateDist && !isVisible;
        // Если игрок не ушёл в тень — враги получают точную текущую позицию Ви; если сместился — штурмуют точку броска в полном бою!
        let alarmPos: Vector4 = relocated ? throwPos : playerNow;

        let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
        let combatInv: stimInvestigateData;
        combatInv.distrationPoint = alarmPos;
        combatInv.attackInstigator = player;
        combatInv.attackInstigatorPosition = alarmPos;
        combatInv.revealsInstigatorPosition = !relocated;

        // 1) Сам выживший враг переходит в полный бой (в обход EnemyVision и SilentSilencers!)
        GameObject.ChangeAttitudeToHostile(npc, player);
        NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat);
        let tt: ref<TargetTrackerComponent> = npc.GetTargetTrackerComponent();
        if IsDefined(tt) {
            tt.AddThreat(player, true, alarmPos, 1.0, -1.0, false);
        }
        if IsDefined(broadcaster) {
            broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.Combat, npc, combatInv);
        }
        // Если локация подключена к системе безопасности — поднимаем общую тревогу базы!
        if IsDefined(npc.GetSecuritySystem()) {
            npc.TriggerSecuritySystemNotification(alarmPos, player, ESecurityNotificationType.COMBAT, gamedataStimType.Combat);
        }

        // 2) Все товарищи в радиусе общей тревоги также переходят в бой!
        TTLongRangeAlertHelper.AlertSquadAround(npc, player, alarmPos, squadRadius, true, includeNeutral, allowMove);
    }

    public static func TriggerWitnessKillReaction(victim: ref<NPCPuppet>, player: ref<PlayerPuppet>, fallbackPos: Vector4, radius: Float) -> Void {
        if radius <= 0.5 || !IsDefined(victim) || !IsDefined(player) {
            return;
        }
        // Срабатывает только если цель действительно погибла или нейтрализована
        if !victim.IsDead() && !ScriptedPuppet.IsDefeated(victim) {
            return;
        }
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(victim.GetGame());
        let includeNeutral: Bool = true;
        let hearRadius: Float = 2.5;
        let moveToBody: Bool = true;
        if IsDefined(sys) {
            let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
            if !cfg.enabled || !cfg.enableWitnessKillReaction {
                return;
            }
            includeNeutral = cfg.reactNeutralGangsAndPatrols;
            hearRadius = cfg.witnessCloseHearRadius;
            moveToBody = cfg.witnessMoveToBody;
        }
        if !TTLongRangeAlertHelper.IsPotentialEnemy(victim, includeNeutral) {
            return;
        }

        let victimPos: Vector4 = victim.GetWorldPosition();
        if Vector4.IsZero(victimPos) {
            victimPos = fallbackPos;
        }

        let allies: array<ref<NPCPuppet>> = TTLongRangeAlertHelper.FindNearbyAllies(victim, player, victimPos, radius, includeNeutral);
        if ArraySize(allies) == 0 {
            return;
        }

        let victimMid: Vector4 = victimPos + new Vector4(0.0, 0.0, 1.15, 0.0);
        let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(victim.GetGame());
        let victimBroadcaster: ref<StimBroadcasterComponent> = victim.GetStimBroadcasterComponent();
        let playerBroadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();

        let bodyInv: stimInvestigateData;
        bodyInv.distrationPoint = victimPos;
        bodyInv.attackInstigator = player;
        bodyInv.victimEntity = victim;
        bodyInv.revealsInstigatorPosition = false;

        let soundInv: stimInvestigateData;
        soundInv.distrationPoint = victimPos;
        soundInv.revealsInstigatorPosition = false;

        let i: Int32 = 0;
        while i < ArraySize(allies) {
            let ally: ref<NPCPuppet> = allies[i];
            if NotEquals(ally.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat) {
                let allyPos: Vector4 = ally.GetWorldPosition();
                let dist: Float = Vector4.Distance(allyPos, victimPos);
                let allyEye: Vector4 = allyPos + new Vector4(0.0, 0.0, 1.55, 0.0);
                let tr: TraceResult;
                let clearLOS: Bool = !IsDefined(sqs)
                    || !sqs.SyncRaycastByCollisionGroup(allyEye, victimMid, n"Static", tr, false, false);

                let noticed: Bool = false;
                if clearLOS {
                    if hearRadius > 0.05 && dist <= hearRadius {
                        // Впритык (<= hearRadius): услышал глухой удар и падение тела прямо рядом
                        noticed = true;
                    } else {
                        let allySense: ref<SenseComponent> = ally.GetSensesComponent();
                        if IsDefined(allySense) && allySense.IsAgentVisible(victim) {
                            noticed = true;
                        } else {
                            // Поле зрения ~160° (±80°) по направлению взгляда товарища
                            let toVictim: Vector4 = victimPos - allyPos;
                            toVictim.Z = 0.0;
                            if Vector4.Length(toVictim) > 0.05 {
                                let fwd: Vector4 = ally.GetWorldForward();
                                fwd.Z = 0.0;
                                if Vector4.Length(fwd) > 0.05 {
                                    if Vector4.Dot(Vector4.Normalize(fwd), Vector4.Normalize(toVictim)) >= 0.17 {
                                        noticed = true;
                                    }
                                }
                            }
                        }
                    }
                }

                if noticed {
                    TTLongRangeAlertHelper.ForceAlertState(ally, player, true);
                    if IsDefined(victimBroadcaster) {
                        victimBroadcaster.SendDrirectStimuliToTarget(victim, gamedataStimType.DeadBody, ally, bodyInv);
                    }
                    if IsDefined(playerBroadcaster) {
                        playerBroadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.SoundDistraction, ally, soundInv);
                    }
                    if moveToBody {
                        TTLongRangeAlertHelper.SendInvestigateCommand(ally, victimPos, victimPos, 1.8, true);
                    }
                }
            }
            i += 1;
        }
    }
}

public class TTWitnessKillCallback extends DelayCallback {
    public let victim: wref<NPCPuppet>;
    public let player: wref<PlayerPuppet>;
    public let hitPos: Vector4;
    public let radius: Float;

    public func Call() -> Void {
        TTLongRangeAlertHelper.TriggerWitnessKillReaction(this.victim, this.player, this.hitPos, this.radius);
    }
}

public class TTLongRangeAlertCallback extends DelayCallback {
    public let target: wref<NPCPuppet>;
    public let player: wref<PlayerPuppet>;
    public let throwPos: Vector4;
    public let squadRadius: Float;

    public func Call() -> Void {
        TTLongRangeAlertHelper.TriggerLongRangeReaction(this.target, this.player, this.throwPos, this.squadRadius, false);
    }
}

public class TTLongRangeEscalateCallback extends DelayCallback {
    public let target: wref<NPCPuppet>;
    public let player: wref<PlayerPuppet>;
    public let throwPos: Vector4;
    public let squadRadius: Float;
    public let relocateDist: Float;

    public func Call() -> Void {
        TTLongRangeAlertHelper.TriggerGeneralAlarm(this.target, this.player, this.throwPos, this.squadRadius, this.relocateDist);
    }
}

public class TTButtHitEndCallback extends DelayCallback {
    public let target: wref<NPCPuppet>;
    public let player: wref<PlayerPuppet>;
    public let hitPos: Vector4;
    public let throwPos: Vector4;
    public let longRangeTriggered: Bool;
    public let squadRadius: Float;
    public let blindID: TweakDBID;
    public let crippleID: TweakDBID;

    public func Call() -> Void {
        if !IsDefined(this.target) || this.target.IsDead() {
            return;
        }
        StatusEffectHelper.RemoveStatusEffect(this.target, this.blindID);
        StatusEffectHelper.RemoveStatusEffect(this.target, this.crippleID);

        if this.longRangeTriggered && IsDefined(this.player) {
            TTLongRangeAlertHelper.TriggerLongRangeReaction(this.target, this.player, this.throwPos, this.squadRadius, true);
            return;
        }

        let broadcaster: ref<StimBroadcasterComponent> = this.target.GetStimBroadcasterComponent();
        if IsDefined(broadcaster) {
            let invData: stimInvestigateData;
            invData.mainDeviceEntity = this.target;
            invData.distrationPoint = this.hitPos;
            invData.investigateController = false;
            broadcaster.TriggerSingleBroadcast(this.target, gamedataStimType.SoundDistraction, 10.0, invData);
        }
    }
}

public class TTHalfSpinDropAlertCallback extends DelayCallback {
    public let dropPos: Vector4;
    public let player: wref<PlayerPuppet>;

    public func Call() -> Void {
        if !IsDefined(this.player) {
            return;
        }
        let game: GameInstance = this.player.GetGame();
        let searchQuery: TargetSearchQuery;
        searchQuery.testedSet = TargetingSet.Complete;
        searchQuery.maxDistance = 12.0;
        searchQuery.ignoreInstigator = true;

        let parts: array<TS_TargetPartInfo>;
        let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(game);
        if !IsDefined(ts) {
            return;
        }
        ts.GetTargetParts(this.player, searchQuery, parts);

        let nearestNPC: wref<NPCPuppet> = null;
        let bestDist: Float = 7.5;
        let i: Int32 = 0;
        while i < ArraySize(parts) {
            let comp: wref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
            if IsDefined(comp) {
                let npc = comp.GetEntity() as NPCPuppet;
                if IsDefined(npc) && !npc.IsDead() && !npc.IsCrowd() && !ScriptedPuppet.IsFriendlyTowardsPlayer(npc) {
                    let d: Float = Vector4.Distance(this.dropPos, npc.GetWorldPosition());
                    if d < bestDist {
                        bestDist = d;
                        nearestNPC = npc;
                    }
                }
            }
            i += 1;
        }

        if IsDefined(nearestNPC) {
            let broadcaster: ref<StimBroadcasterComponent> = nearestNPC.GetStimBroadcasterComponent();
            if IsDefined(broadcaster) {
                let invData: stimInvestigateData;
                invData.distrationPoint = this.dropPos;
                invData.attackInstigator = this.player;
                invData.attackInstigatorPosition = this.dropPos;
                invData.revealsInstigatorPosition = false;
                broadcaster.TriggerSingleBroadcast(nearestNPC, gamedataStimType.Alarm, 12.0, invData);
                broadcaster.TriggerSingleBroadcast(nearestNPC, gamedataStimType.SoundDistraction, 12.0, invData);
            }
        }
    }
}

// ============================================================================
// 5. Выбор стиля для каждой ячейки прямо в колесе оружия (RadialWheelController)
// ============================================================================

@addField(RadialWheelController)
private let m_ttWheelPanel: ref<inkCanvas>;

@addField(RadialWheelController)
private let m_ttWheelHeader: ref<inkText>;

@addField(RadialWheelController)
private let m_ttWheelStyleText: ref<inkText>;

@addField(RadialWheelController)
private let m_ttWheelTierText: ref<inkText>;

@addField(RadialWheelController)
private let m_ttWheelDescText: ref<inkText>;

@addField(RadialWheelController)
private let m_ttWheelAccent: ref<inkRectangle>;

@addMethod(RadialWheelController)
private func TT_EnsureWheelBanner() -> Void {
    if IsDefined(this.m_ttWheelPanel) {
        return;
    }
    let root = this.GetRootCompoundWidget();
    if !IsDefined(root) {
        return;
    }

    let panel = new inkCanvas();
    panel.SetName(n"TT_WheelStylePanel");
    panel.SetFitToContent(false);
    panel.SetAnchor(inkEAnchor.BottomCenter);
    panel.SetAnchorPoint(new Vector2(0.5, 1.0));
    panel.SetSize(new Vector2(680.0, 154.0));
    panel.SetMargin(new inkMargin(0.0, 0.0, 0.0, 165.0));
    panel.SetVisible(false);

    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    bg.SetTintColor(new HDRColor(0.04, 0.06, 0.09, 0.90));
    bg.Reparent(panel);

    let accent = new inkRectangle();
    accent.SetAnchor(inkEAnchor.TopLeft);
    accent.SetSize(new Vector2(680.0, 4.0));
    accent.SetTintColor(new HDRColor(0.32, 0.92, 1.0, 0.95));
    accent.Reparent(panel);

    let hdr = new inkText();
    hdr.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    hdr.SetFontStyle(n"Semi-Bold");
    hdr.SetFontSize(21);
    hdr.SetAnchor(inkEAnchor.TopCenter);
    hdr.SetAnchorPoint(new Vector2(0.5, 0.0));
    hdr.SetMargin(new inkMargin(0.0, 12.0, 0.0, 0.0));
    hdr.SetTintColor(new HDRColor(0.75, 0.82, 0.88, 0.90));
    hdr.SetFitToContent(true);
    hdr.Reparent(panel);

    let styleTxt = new inkText();
    styleTxt.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    styleTxt.SetFontStyle(n"Bold");
    styleTxt.SetFontSize(34);
    styleTxt.SetAnchor(inkEAnchor.TopCenter);
    styleTxt.SetAnchorPoint(new Vector2(0.5, 0.0));
    styleTxt.SetMargin(new inkMargin(0.0, 42.0, 0.0, 0.0));
    styleTxt.SetFitToContent(true);
    styleTxt.Reparent(panel);

    let tierTxt = new inkText();
    tierTxt.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    tierTxt.SetFontStyle(n"Semi-Bold");
    tierTxt.SetFontSize(20);
    tierTxt.SetAnchor(inkEAnchor.TopCenter);
    tierTxt.SetAnchorPoint(new Vector2(0.5, 0.0));
    tierTxt.SetMargin(new inkMargin(0.0, 86.0, 0.0, 0.0));
    tierTxt.SetTintColor(new HDRColor(0.82, 0.90, 0.96, 0.92));
    tierTxt.SetFitToContent(true);
    tierTxt.Reparent(panel);

    let descTxt = new inkText();
    descTxt.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    descTxt.SetFontStyle(n"Medium");
    descTxt.SetFontSize(20);
    descTxt.SetAnchor(inkEAnchor.BottomCenter);
    descTxt.SetAnchorPoint(new Vector2(0.5, 1.0));
    descTxt.SetMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
    descTxt.SetTintColor(new HDRColor(0.78, 0.85, 0.90, 0.92));
    descTxt.SetFitToContent(true);
    descTxt.Reparent(panel);

    panel.Reparent(root);
    this.m_ttWheelPanel = panel;
    this.m_ttWheelHeader = hdr;
    this.m_ttWheelStyleText = styleTxt;
    this.m_ttWheelTierText = tierTxt;
    this.m_ttWheelDescText = descTxt;
    this.m_ttWheelAccent = accent;
}

@addMethod(RadialWheelController)
private func TT_GetThrowableSlotIndex(slot: ref<WeaponRadialSlot>) -> Int32 {
    if !IsDefined(slot) || IsDefined(slot as CyclableRadialSlot) {
        return -1;
    }
    let ctrl: wref<InventoryItemDisplayController> = this.GetController(slot);
    if !IsDefined(ctrl) {
        return -1;
    }
    let itemData: InventoryItemData = ctrl.GetItemData();
    let slotIdx: Int32 = InventoryItemData.GetSlotIndex(itemData);
    if slotIdx < 0 || slotIdx > 2 {
        return -1;
    }
    let gData: wref<gameItemData> = InventoryItemData.GetGameItemData(itemData);
    let player = this.GetPlayer() as PlayerPuppet;
    if IsDefined(player) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
        if IsDefined(sys) && sys.IsKnifeItemData(gData) {
            return slotIdx;
        }
    }
    return -1;
}

@addMethod(RadialWheelController)
private func TT_UpdateWheelStyleBanner() -> Void {
    this.TT_EnsureWheelBanner();
    if !IsDefined(this.m_ttWheelPanel) {
        return;
    }
    let player = this.GetPlayer() as PlayerPuppet;
    if !this.isActive || this.m_activeTab != 0 || !IsDefined(player) {
        this.m_ttWheelPanel.SetVisible(false);
        return;
    }
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
    if !IsDefined(sys) || !sys.HasAnyCustomEnabled() {
        this.m_ttWheelPanel.SetVisible(false);
        return;
    }
    let slotIdx: Int32 = this.TT_GetThrowableSlotIndex(this.activeSlot);
    if slotIdx < 0 {
        this.m_ttWheelPanel.SetVisible(false);
        return;
    }

    let style: EThrowingStyle = sys.GetStyleForSlot(slotIdx);
    let tier: ECoolMasteryTier = sys.GetCoolTier(player);
    let color: HDRColor = sys.GetStyleColor(style);

    if sys.IsRussianUI() {
        this.m_ttWheelHeader.SetText("СТИЛЬ МЕТАНИЯ — ЯЧЕЙКА " + IntToString(slotIdx + 1) + "  (сменить: ◀ / ▶)");
    } else {
        this.m_ttWheelHeader.SetText("THROWING STYLE — SLOT " + IntToString(slotIdx + 1) + "  (switch: ◀ / ▶)");
    }
    this.m_ttWheelStyleText.SetText("◄   " + sys.GetStyleHudTag(style, tier) + "   ►");
    this.m_ttWheelStyleText.SetTintColor(color);
    this.m_ttWheelAccent.SetTintColor(color);
    let coolLine: String = sys.GetCoolStatusLine(player, tier, true);
    if StrLen(coolLine) > 0 {
        this.m_ttWheelTierText.SetText(coolLine);
        this.m_ttWheelTierText.SetVisible(true);
    } else {
        this.m_ttWheelTierText.SetVisible(false);
    }
    this.m_ttWheelDescText.SetText(sys.GetStyleShortDesc(style, tier));
    this.m_ttWheelPanel.SetVisible(true);
}

@wrapMethod(RadialWheelController)
private func SetActiveSlot(newActiveSlot: ref<WeaponRadialSlot>) -> Bool {
    let changed: Bool = wrappedMethod(newActiveSlot);
    if changed {
        if this.GetRootWidget().IsVisible() && this.m_activeTab == 0 {
            this.UpdateInputHints();
        }
        this.TT_UpdateWheelStyleBanner();
    }
    return changed;
}

@wrapMethod(RadialWheelController)
private func UpdateInputHints() -> Void {
    wrappedMethod();
    if this.m_activeTab == 0 && this.isActive {
        let player = this.GetPlayer() as PlayerPuppet;
        if IsDefined(player) {
            let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
            if IsDefined(sys) && sys.HasAnyCustomEnabled() && this.TT_GetThrowableSlotIndex(this.activeSlot) >= 0 {
                this.AddInputHint(this.cycleInputHintDataLeft, true);
                this.AddInputHint(this.cycleInputHintDataRight, true);
            }
        }
    }
}

@wrapMethod(RadialWheelController)
private func UpdateActiveTooltip() -> Void {
    wrappedMethod();
    this.TT_UpdateWheelStyleBanner();
}

@wrapMethod(RadialWheelController)
private func Shutdown() -> Void {
    if IsDefined(this.m_ttWheelPanel) {
        this.m_ttWheelPanel.SetVisible(false);
    }
    wrappedMethod();
}

@wrapMethod(RadialWheelController)
protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if this.isActive && this.m_activeTab == 0 && IsDefined(this.activeSlot) && ListenerAction.IsButtonJustPressed(action) {
        let aName: CName = ListenerAction.GetName(action);
        if Equals(aName, n"UI_PreviousAbility") || Equals(aName, n"UI_NextAbility") {
            let slotIdx: Int32 = this.TT_GetThrowableSlotIndex(this.activeSlot);
            if slotIdx >= 0 {
                let player = this.GetPlayer() as PlayerPuppet;
                if IsDefined(player) {
                    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
                    if IsDefined(sys) && sys.HasAnyCustomEnabled() {
                        let dir: Int32 = Equals(aName, n"UI_NextAbility") ? 1 : -1;
                        sys.CycleStyleForSlot(slotIdx, dir, player);
                        this.PlayLibraryAnimation(n"cycle_hotkey");
                        this.TT_UpdateWheelStyleBanner();
                        return true;
                    }
                }
            }
        }
    }
    return wrappedMethod(action, consumer);
}

// ============================================================================
// 6. Двойное нажатие прицела для переключения стиля текущего ножа (PlayerPuppet)
// ============================================================================

@addField(PlayerPuppet)
private let m_ttLastAimTapTime: Float;

@wrapMethod(PlayerPuppet)
protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    let ret: Bool = wrappedMethod(action, consumer);
    let actionName: CName = ListenerAction.GetName(action);
    if Equals(actionName, n"MeleeBlock") || Equals(actionName, n"CameraAim") {
        if ListenerAction.IsButtonJustPressed(action) {
            let weapon: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(this);
            let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
            if IsDefined(sys) && sys.GetConfig().enableDoubleTapAimSwitch && sys.IsKnifeWeapon(weapon) {
                let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGame()));
                let delta: Float = now - this.m_ttLastAimTapTime;
                if delta > 0.04 && delta <= 0.38 {
                    if sys.HasAnyCustomEnabled() {
                        sys.CycleActiveStyle(this);
                    }
                    this.m_ttLastAimTapTime = 0.0;
                } else if delta > 0.04 || this.m_ttLastAimTapTime <= 0.0 {
                    this.m_ttLastAimTapTime = now;
                }
            }
        }
    }
    return ret;
}

// ============================================================================
// 7. HUD-индикатор активного стиля над иконкой ножа в правом нижнем углу
//    (WeaponRosterGameController — полностью совместим с Limited HUD)
// ============================================================================

@addField(WeaponRosterGameController)
private let m_ttRosterLabel: ref<inkText>;

@addField(WeaponRosterGameController)
private let m_ttRosterTierLabel: ref<inkText>;

@addMethod(WeaponRosterGameController)
public func TT_RefreshStyleLabel() -> Void {
    if !IsDefined(this.m_ttRosterLabel) {
        return;
    }
    let player: ref<PlayerPuppet> = this.m_player;
    if !IsDefined(player) {
        player = this.GetPlayerControlledObject() as PlayerPuppet;
    }
    if !IsDefined(player) {
        this.m_ttRosterLabel.SetVisible(false);
        if IsDefined(this.m_ttRosterTierLabel) { this.m_ttRosterTierLabel.SetVisible(false); }
        return;
    }
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
    if !IsDefined(sys) || !sys.HasAnyCustomEnabled() {
        this.m_ttRosterLabel.SetVisible(false);
        if IsDefined(this.m_ttRosterTierLabel) { this.m_ttRosterTierLabel.SetVisible(false); }
        return;
    }
    let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
    if !cfg.showHudLabel {
        this.m_ttRosterLabel.SetVisible(false);
        if IsDefined(this.m_ttRosterTierLabel) { this.m_ttRosterTierLabel.SetVisible(false); }
        return;
    }
    let activeWeapon: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(player);
    if !sys.IsKnifeWeapon(activeWeapon) {
        this.m_ttRosterLabel.SetVisible(false);
        if IsDefined(this.m_ttRosterTierLabel) { this.m_ttRosterTierLabel.SetVisible(false); }
        return;
    }

    let style: EThrowingStyle = sys.GetActiveStyle(player, activeWeapon);
    let tier: ECoolMasteryTier = sys.GetCoolTier(player);
    let coolLine: String = sys.GetCoolStatusLine(player, tier, false);
    let hasCoolLine: Bool = StrLen(coolLine) > 0 && IsDefined(this.m_ttRosterTierLabel);
    let tierFontSize: Int32 = Max(13, cfg.hudFontSize - 6);
    let baseTop: Float = 60.0 - cfg.hudOffsetY;

    this.m_ttRosterLabel.SetFontSize(cfg.hudFontSize);
    if hasCoolLine {
        this.m_ttRosterLabel.SetMargin(new inkMargin(0.0, baseTop - Cast<Float>(tierFontSize + 5), cfg.hudOffsetX, 0.0));
    } else {
        this.m_ttRosterLabel.SetMargin(new inkMargin(0.0, baseTop, cfg.hudOffsetX, 0.0));
    }

    if sys.IsLowStaminaFlashActive(player.GetGame()) {
        let lowTag: String = sys.IsRussianUI() ? "  (МАЛО ВЫНОСЛ.)" : "  (LOW STAMINA)";
        this.m_ttRosterLabel.SetText(sys.GetStyleHudTag(style, tier) + lowTag);
        this.m_ttRosterLabel.SetTintColor(new HDRColor(1.0, 0.22, 0.22, 1.0));
    } else {
        this.m_ttRosterLabel.SetText(sys.GetStyleHudTag(style, tier));
        this.m_ttRosterLabel.SetTintColor(sys.GetStyleColor(style));
    }
    this.m_ttRosterLabel.SetVisible(true);

    if IsDefined(this.m_ttRosterTierLabel) {
        if hasCoolLine {
            this.m_ttRosterTierLabel.SetFontSize(tierFontSize);
            this.m_ttRosterTierLabel.SetMargin(new inkMargin(0.0, baseTop, cfg.hudOffsetX, 0.0));
            this.m_ttRosterTierLabel.SetText(coolLine);
            this.m_ttRosterTierLabel.SetTintColor(new HDRColor(0.82, 0.90, 0.96, 0.88));
            this.m_ttRosterTierLabel.SetVisible(true);
        } else {
            this.m_ttRosterTierLabel.SetVisible(false);
        }
    }
}

@wrapMethod(WeaponRosterGameController)
protected cb func OnInitialize() -> Bool {
    let ret: Bool = wrappedMethod();
    if !IsDefined(this.m_ttRosterLabel) {
        // Крепим к корневому inkCanvas (а НЕ в inkHorizontalPanel m_onFootContainer), чтобы не раздвигать иконки оружия и персонажа!
        let parent: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
        if IsDefined(parent) {
            let lbl = new inkText();
            lbl.SetName(n"TT_RosterStyleLabel");
            lbl.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
            lbl.SetFontStyle(n"Bold");
            lbl.SetFontSize(26);
            lbl.SetFitToContent(true);
            lbl.SetAnchor(inkEAnchor.TopRight);
            lbl.SetAnchorPoint(new Vector2(1.0, 1.0));
            lbl.SetHAlign(inkEHorizontalAlign.Right);
            lbl.SetVAlign(inkEVerticalAlign.Bottom);
            lbl.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
            lbl.SetVisible(false);
            lbl.Reparent(parent);
            this.m_ttRosterLabel = lbl;

            let tierLbl = new inkText();
            tierLbl.SetName(n"TT_RosterTierLabel");
            tierLbl.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
            tierLbl.SetFontStyle(n"Semi-Bold");
            tierLbl.SetFontSize(20);
            tierLbl.SetFitToContent(true);
            tierLbl.SetAnchor(inkEAnchor.TopRight);
            tierLbl.SetAnchorPoint(new Vector2(1.0, 1.0));
            tierLbl.SetHAlign(inkEHorizontalAlign.Right);
            tierLbl.SetVAlign(inkEVerticalAlign.Bottom);
            tierLbl.SetMargin(new inkMargin(0.0, 34.0, 0.0, 0.0));
            tierLbl.SetVisible(false);
            tierLbl.Reparent(parent);
            this.m_ttRosterTierLabel = tierLbl;
        }
    }
    return ret;
}

@wrapMethod(WeaponRosterGameController)
protected cb func OnPlayerAttach(playerPuppet: ref<GameObject>) -> Bool {
    let ret: Bool = wrappedMethod(playerPuppet);
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(playerPuppet.GetGame());
    if IsDefined(sys) {
        sys.RegisterWeaponRoster(this);
    }
    return ret;
}

@wrapMethod(WeaponRosterGameController)
protected cb func OnWeaponDataChanged(value: Variant) -> Bool {
    let ret: Bool = wrappedMethod(value);
    this.TT_RefreshStyleLabel();
    return ret;
}

@wrapMethod(WeaponRosterGameController)
private func Unfold() -> Void {
    wrappedMethod();
    this.TT_RefreshStyleLabel();
}

// ============================================================================
// 7A. «Глазомер метателя» — дистанция под прицелом во время прицеливания ножом
// ============================================================================

@addField(gameuiCrosshairContainerController)
private let m_ttRangeLabel: ref<inkText>;

@addField(gameuiCrosshairContainerController)
private let m_ttRangeHintLabel: ref<inkText>;

@addMethod(gameuiCrosshairContainerController)
public func TT_UpdateRangefinder(distText: String, hintText: String, color: HDRColor) -> Void {
    if !IsDefined(this.m_ttRangeLabel) {
        let root: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
        if IsDefined(root) {
            let lbl = new inkText();
            lbl.SetName(n"TT_RangefinderLabel");
            lbl.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
            lbl.SetFontStyle(n"Bold");
            lbl.SetFontSize(22);
            lbl.SetFitToContent(true);
            lbl.SetAnchor(inkEAnchor.Centered);
            lbl.SetAnchorPoint(new Vector2(0.5, 0.0));
            lbl.SetHAlign(inkEHorizontalAlign.Center);
            lbl.SetVAlign(inkEVerticalAlign.Top);
            lbl.SetMargin(new inkMargin(0.0, 44.0, 0.0, 0.0));
            lbl.SetVisible(false);
            lbl.Reparent(root);
            this.m_ttRangeLabel = lbl;

            let hintLbl = new inkText();
            hintLbl.SetName(n"TT_RangefinderHintLabel");
            hintLbl.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
            hintLbl.SetFontStyle(n"Semi-Bold");
            hintLbl.SetFontSize(18);
            hintLbl.SetFitToContent(true);
            hintLbl.SetAnchor(inkEAnchor.Centered);
            hintLbl.SetAnchorPoint(new Vector2(0.5, 0.0));
            hintLbl.SetHAlign(inkEHorizontalAlign.Center);
            hintLbl.SetVAlign(inkEVerticalAlign.Top);
            hintLbl.SetMargin(new inkMargin(0.0, 68.0, 0.0, 0.0));
            hintLbl.SetVisible(false);
            hintLbl.Reparent(root);
            this.m_ttRangeHintLabel = hintLbl;
        }
    }
    if IsDefined(this.m_ttRangeLabel) {
        this.m_ttRangeLabel.SetText(distText);
        this.m_ttRangeLabel.SetTintColor(color);
        this.m_ttRangeLabel.SetVisible(true);
    }
    if IsDefined(this.m_ttRangeHintLabel) {
        if StrLen(hintText) > 0 {
            this.m_ttRangeHintLabel.SetText(hintText);
            this.m_ttRangeHintLabel.SetTintColor(color);
            this.m_ttRangeHintLabel.SetVisible(true);
        } else {
            this.m_ttRangeHintLabel.SetVisible(false);
        }
    }
}

@addMethod(gameuiCrosshairContainerController)
public func TT_HideRangefinder() -> Void {
    if IsDefined(this.m_ttRangeLabel) {
        this.m_ttRangeLabel.SetVisible(false);
    }
    if IsDefined(this.m_ttRangeHintLabel) {
        this.m_ttRangeHintLabel.SetVisible(false);
    }
}

@wrapMethod(gameuiCrosshairContainerController)
protected cb func OnPlayerAttach(playerGameObject: ref<GameObject>) -> Bool {
    let ret: Bool = wrappedMethod(playerGameObject);
    if IsDefined(playerGameObject) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(playerGameObject.GetGame());
        if IsDefined(sys) {
            sys.RegisterCrosshairContainer(this);
        }
    }
    return ret;
}

@wrapMethod(gameuiCrosshairContainerController)
protected cb func OnPlayerDetach(playerGameObject: ref<GameObject>) -> Bool {
    this.TT_HideRangefinder();
    return wrappedMethod(playerGameObject);
}

// Блокировка броска «Безобороткой+», если текущая выносливость ниже заданного порога (по умолчанию 50%)
@wrapMethod(MeleeThrowAttackDecisions)
protected const func EnterCondition(const stateContext: ref<StateContext>, const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
    if !wrappedMethod(stateContext, scriptInterface) {
        return false;
    }
    let player = scriptInterface.executionOwner as PlayerPuppet;
    let weapon: ref<WeaponObject> = MeleeTransition.GetWeaponObject(scriptInterface);
    if IsDefined(player) && IsDefined(weapon) && !RPGManager.HasStatFlag(player, gamedataStatType.CanIgnoreStamina) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
        if IsDefined(sys) && sys.IsKnifeWeapon(weapon) {
            let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
            if cfg.enabled && cfg.enableExtendedNoSpin && cfg.noSpinEnableStaminaCost && cfg.noSpinStaminaCostPct > 0 {
                let style: EThrowingStyle = sys.GetActiveStyle(player, weapon);
                if Equals(style, EThrowingStyle.ExtendedNoSpin) {
                    let curStaminaPct: Float = GameInstance.GetStatPoolsSystem(scriptInterface.GetGame()).GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Stamina, true);
                    if curStaminaPct < Cast<Float>(cfg.noSpinStaminaCostPct) {
                        sys.PlayLowStaminaFeedback(player);
                        return false;
                    }
                }
            }
        }
    }
    return true;
}

@wrapMethod(MeleeEquippingEvents)
public func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
    wrappedMethod(stateContext, scriptInterface);
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
    if IsDefined(sys) {
        sys.RefreshHudLabel();
    }
}

// ============================================================================
// 7B. Встроенный 3D-шлейф предпросмотра рикошета движка (weaponPreview / ricochet)
// ============================================================================

@wrapMethod(DefaultTransition)
protected func ShowAttackPreview(showIfAiming: Bool, weaponObject: ref<WeaponObject>, scriptInterface: ref<StateGameScriptInterface>, stateContext: ref<StateContext>) -> Void {
    let player = scriptInterface.executionOwner as PlayerPuppet;
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
    if IsDefined(player) && IsDefined(weaponObject) && IsDefined(sys) && sys.IsKnifeWeapon(weaponObject) {
        if showIfAiming && sys.CanUseRicochet(player, weaponObject) && sys.GetConfig().ricochetShowPreview {
            sys.EnableNativeRicochetPreview(player, weaponObject);
        } else {
            sys.DisableNativeRicochetPreview(player, weaponObject);
        }
        return;
    }
    wrappedMethod(showIfAiming, weaponObject, scriptInterface, stateContext);
}

@wrapMethod(MeleeTargetingEvents)
public func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
    wrappedMethod(stateContext, scriptInterface);
    let player = scriptInterface.executionOwner as PlayerPuppet;
    let weapon: ref<WeaponObject> = MeleeTransition.GetWeaponObject(scriptInterface);
    if IsDefined(player) && IsDefined(weapon) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
        if IsDefined(sys) {
            if sys.CanUseRicochet(player, weapon) && sys.GetConfig().ricochetShowPreview {
                sys.EnableNativeRicochetPreview(player, weapon);
            }
            if sys.IsKnifeWeapon(weapon) || (sys.IsAxeWeapon(weapon) && sys.GetConfig().enableAxeRotationalRule) {
                sys.StartRangefinder(player);
            }
        }
    }
}

@wrapMethod(MeleeTargetingEvents)
public func OnCommonExit(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
    let player = scriptInterface.executionOwner as PlayerPuppet;
    let weapon: ref<WeaponObject> = MeleeTransition.GetWeaponObject(scriptInterface);
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
    if IsDefined(sys) {
        sys.DisableNativeRicochetPreview(player, weapon);
        sys.ClearAimAntiDodge();
        sys.StopRangefinder();
    }
    wrappedMethod(stateContext, scriptInterface);
}

// ============================================================================
// 7C. Анти-уворот боссов и врагов от «Полуоборота» и «Безоборотки+» (-80% по умолчанию)
// ============================================================================

@wrapMethod(MeleeThrowAttackEvents)
public func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
    let player = scriptInterface.executionOwner as PlayerPuppet;
    let weapon: ref<WeaponObject> = MeleeTransition.GetWeaponObject(scriptInterface);
    if IsDefined(player) && IsDefined(weapon) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(scriptInterface.GetGame());
        if IsDefined(sys) && sys.IsKnifeWeapon(weapon) {
            sys.BeginThrowAntiDodge(scriptInterface.GetGame(), sys.GetActiveStyle(player, weapon));
        }
    }
    wrappedMethod(stateContext, scriptInterface);
}

@wrapMethod(NPCPuppet)
protected cb func OnMelee(value: Int32) -> Bool {
    let player: ref<PlayerPuppet> = GetPlayer(this.GetGame());
    if IsDefined(player) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
        if IsDefined(sys) {
            if value == EnumInt(gamePSMMeleeWeapon.Targeting) {
                if sys.IsActiveAntiDodgeAim(player) && sys.RollAimAntiDodge(this.GetGame(), this.GetEntityID()) {
                    // Подавляем стимул AimingAt, чтобы босс/Керензиков не начинал уворот заранее при прицеливании
                    return true;
                }
            } else if value != EnumInt(gamePSMMeleeWeapon.ChargedHold) {
                sys.ClearAimAntiDodge();
            }
        }
    }
    return wrappedMethod(value);
}

@wrapMethod(StimBroadcasterComponent)
public func TriggerSingleBroadcast(contextOwner: wref<GameObject>, gdStimType: gamedataStimType, opt radius: Float, opt investigateData: stimInvestigateData, opt propagationChange: Bool) -> Void {
    if Equals(gdStimType, gamedataStimType.MeleeAttack) && propagationChange && IsDefined(contextOwner as PlayerPuppet) {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(contextOwner.GetGame());
        if IsDefined(sys) && sys.ShouldSuppressEnemyDodgeNow(contextOwner.GetGame()) {
            // Подавляем предупреждающий стимул броска, запускающий уворот боссов/Керензикова
            return;
        }
    }
    wrappedMethod(contextOwner, gdStimType, radius, investigateData, propagationChange);
}

@wrapMethod(AIHumanComponent)
public func TryBulletDodgeOpportunity() -> Bool {
    let owner = this.GetEntity() as ScriptedPuppet;
    if IsDefined(owner) && !owner.IsPlayer() {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(owner.GetGame());
        if IsDefined(sys) && sys.ShouldSuppressEnemyDodgeNow(owner.GetGame()) {
            return false;
        }
    }
    return wrappedMethod();
}

@wrapMethod(SimpleShouldEvadeCondition)
protected func Check(context: ScriptExecutionContext) -> AIbehaviorConditionOutcomes {
    let owner: ref<GameObject> = ScriptExecutionContext.GetOwner(context);
    if IsDefined(owner) && !owner.IsPlayer() {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(owner.GetGame());
        if IsDefined(sys) && sys.ShouldSuppressEnemyDodgeNow(owner.GetGame()) {
            return Cast<AIbehaviorConditionOutcomes>(false);
        }
    }
    return wrappedMethod(context);
}

@wrapMethod(AICondition)
public static func Check(const context: ScriptExecutionContext, condition: wref<AIDodgeCountCond_Record>) -> Bool {
    let owner: ref<GameObject> = ScriptExecutionContext.GetOwner(context);
    if IsDefined(owner) && !owner.IsPlayer() && IsDefined(condition) && condition.MaxDodgeCount() >= 0 {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(owner.GetGame());
        if IsDefined(sys) && sys.ShouldSuppressEnemyDodgeNow(owner.GetGame()) {
            return condition.Invert() ? true : false;
        }
    }
    return wrappedMethod(context, condition);
}

@wrapMethod(DamageSystem)
private func ProcessDodge(hitEvent: ref<gameHitEvent>) -> Void {
    if IsDefined(hitEvent) && IsDefined(hitEvent.target) && !hitEvent.target.IsPlayer()
        && IsDefined(hitEvent.attackData) && AttackData.IsThrown(hitEvent.attackData.GetAttackType())
        && IsDefined(hitEvent.attackData.GetInstigator() as PlayerPuppet)
    {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(hitEvent.target.GetGame());
        if IsDefined(sys) && sys.IsHitAntiDodgeSuppressed(hitEvent) {
            return;
        }
    }
    wrappedMethod(hitEvent);
}

@wrapMethod(DamageSystem)
private func ProcessEvasion(hitEvent: ref<gameHitEvent>) -> Void {
    if IsDefined(hitEvent) && IsDefined(hitEvent.target) && !hitEvent.target.IsPlayer()
        && IsDefined(hitEvent.attackData) && AttackData.IsThrown(hitEvent.attackData.GetAttackType())
        && IsDefined(hitEvent.attackData.GetInstigator() as PlayerPuppet)
    {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(hitEvent.target.GetGame());
        if IsDefined(sys) && sys.IsHitAntiDodgeSuppressed(hitEvent) {
            return;
        }
    }
    wrappedMethod(hitEvent);
}

// ============================================================================
// 8. Отскок ножа (как от машины) при попадании рукоятью во «Вращательной»
// ============================================================================

@addField(ThrowingMeleeCollisionEvaluator)
public let m_ttMelee: wref<MeleeProjectile>;

@wrapMethod(ThrowingMeleeCollisionEvaluator)
protected func EvaluateCollision(defaultOnCollisionAction: gameprojectileOnCollisionAction, params: ref<CollisionEvaluatorParams>) -> gameprojectileOnCollisionAction {
    if IsDefined(this.m_ttMelee) {
        // 1) Рикошет ножа от твёрдых поверхностей на ранге «Легенда» (1 реалистичный отскок)
        if this.m_ttMelee.m_ttCanRicochet && this.m_ttMelee.m_ttRicochetCount == 0 && !this.m_ttMelee.m_ttDropped {
            let hitNpc = params.target as NPCPuppet;
            if !IsDefined(hitNpc) && !params.isWaterSurface && !params.isPiercableSurface {
                let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.m_ttMelee.GetGame());
                let maxAng: Float = 60.0;
                if IsDefined(sys) {
                    maxAng = Cast<Float>(sys.GetConfig().ricochetMaxAngle);
                }

                // Вычисляем точный угол падения к плоскости поверхности (0° = скользящий, 90° = прямо в лоб)
                let allowBounce: Bool = params.isAutoBounceSurface;
                if !allowBounce {
                    let inDir: Vector4 = Vector4.Length(this.m_ttMelee.m_ttLastMoveDir) > 0.1
                        ? Vector4.Normalize(this.m_ttMelee.m_ttLastMoveDir)
                        : Vector4.Normalize(params.position - this.m_ttMelee.m_ttLaunchPos);
                    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.m_ttMelee.GetGame());
                    let tr: TraceResult;
                    if IsDefined(sqs) && sqs.SyncRaycastByCollisionGroup(params.position - inDir * 0.5, params.position + inDir * 0.5, n"Static", tr, false, false) && TraceResult.IsValid(tr) {
                        let n: Vector4 = Vector4.Normalize(Vector4.Vector3To4(tr.normal));
                        let incAngleDeg: Float = Rad2Deg(AsinF(ClampF(AbsF(Vector4.Dot(inDir, n)), 0.0, 1.0)));
                        allowBounce = incAngleDeg <= maxAng;
                    } else {
                        allowBounce = true;
                    }
                }

                if allowBounce {
                    this.m_ttMelee.m_ttRicochetCount = 1;
                    this.m_ttMelee.m_ttRicochetBouncePending = true;
                    this.m_ttMelee.m_ttRicochetPos = params.position;
                    this.m_ttMelee.TT_ConfigureRicochetEnergy();
                    return gameprojectileOnCollisionAction.Bounce;
                }
            }
        }

        // 2) Отскок рукоятью во «Вращательном» и у «Иммерсивного топора» (работает и по NPC, и по стенам/препятствиям!)
        if Equals(this.m_ttMelee.m_ttStyle, EThrowingStyle.Rotational) || this.m_ttMelee.m_ttIsAxeRule {
            if this.m_ttMelee.m_ttButtHit && params.numBounces >= 1u {
                return gameprojectileOnCollisionAction.StopAndStick;
            }
            if !params.isWaterSurface && !params.isPiercableSurface {
                if !this.m_ttMelee.m_ttButtRollDone {
                    this.m_ttMelee.m_ttButtRollDone = true;
                    let hitDist: Float = this.m_ttMelee.TT_GetExactHitDist(params.position);
                    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.m_ttMelee.GetGame());
                    if IsDefined(sys) {
                        this.m_ttMelee.m_ttButtHit = sys.RollRotationalButtHit(hitDist, this.m_ttMelee.m_ttTier, this.m_ttMelee.m_ttIsAxeRule);
                    }
                }
                if this.m_ttMelee.m_ttButtHit {
                    this.m_ttMelee.TT_ConfigureButtBounceEnergy();
                    return gameprojectileOnCollisionAction.Bounce;
                }
            }
        }
    }
    return wrappedMethod(defaultOnCollisionAction, params);
}

// ============================================================================
// 9. Физика, вращение в полёте, падение и замедление отката (MeleeProjectile)
// ============================================================================

@addField(MeleeProjectile)
public let m_ttStyle: EThrowingStyle;

@addField(MeleeProjectile)
public let m_ttIsAxeRule: Bool;

@addField(MeleeProjectile)
public let m_ttTier: ECoolMasteryTier;

@addField(MeleeProjectile)
public let m_ttHalfSpinMaxDist: Float;

@addField(MeleeProjectile)
public let m_ttLaunchPos: Vector4;

@addField(MeleeProjectile)
public let m_ttEyeOrigin: Vector4;

@addMethod(MeleeProjectile)
public func TT_GetExactHitDist(hitPos: Vector4) -> Float {
    let origin: Vector4 = !Vector4.IsZero(this.m_ttEyeOrigin) ? this.m_ttEyeOrigin : this.m_ttLaunchPos;
    if !Vector4.IsZero(origin) && !Vector4.IsZero(hitPos) {
        if this.m_ttRicochetCount > 0 && !Vector4.IsZero(this.m_ttRicochetPos) {
            return Vector4.Distance(origin, this.m_ttRicochetPos) + Vector4.Distance(this.m_ttRicochetPos, hitPos);
        }
        return Vector4.Distance(origin, hitPos);
    }
    return this.m_ttTraveledDist;
}

@addField(MeleeProjectile)
public let m_ttFirstTickPos: Vector4;

@addField(MeleeProjectile)
public let m_ttLastPos: Vector4;

@addField(MeleeProjectile)
public let m_ttTraveledDist: Float;

@addField(MeleeProjectile)
public let m_ttWillDropAt1m: Bool;

@addField(MeleeProjectile)
public let m_ttDropped: Bool;

@addField(MeleeProjectile)
public let m_ttButtRollDone: Bool;

@addField(MeleeProjectile)
public let m_ttButtHit: Bool;

@addField(MeleeProjectile)
public let m_ttButtImpactProcessed: Bool;

@addField(MeleeProjectile)
public let m_ttAlertScheduled: Bool;

@addField(MeleeProjectile)
public let m_ttWitnessScheduled: Bool;

@addField(MeleeProjectile)
public let m_ttLongRangeScheduled: Bool;

@addField(MeleeProjectile)
public let m_ttSpentStamina: Float;

@addMethod(MeleeProjectile)
public func TT_GetWeapon() -> wref<GameObject> {
    return this.m_weapon;
}

@addField(MeleeProjectile)
public let m_ttCooldownModified: Bool;

@addField(MeleeProjectile)
public let m_ttLaunchInitialized: Bool;

@addField(MeleeProjectile)
public let m_ttCanRicochet: Bool;

@addField(MeleeProjectile)
public let m_ttRicochetCount: Int32;

@addField(MeleeProjectile)
public let m_ttRicochetBouncePending: Bool;

@addField(MeleeProjectile)
public let m_ttRicochetPos: Vector4;

@addField(MeleeProjectile)
public let m_ttLastMoveDir: Vector4;

@addField(MeleeProjectile)
public let m_ttLaunchToken: Int32;

@addField(MeleeProjectile)
public let m_ttDespawnScheduled: Bool;

@addField(MeleeProjectile)
public let m_ttDespawnDelayID: DelayID;

@addField(MeleeProjectile)
public let m_ttAntiDodgeSuppress: Bool;

@addField(MeleeProjectile)
public let m_ttHalfSpinMomentum: Bool;

@addField(MeleeProjectile)
private let m_ttMeshSnapshots: array<ref<TTMeshSnapshot>>;

public class TTDelayedDespawnCallback extends DelayCallback {
    public let melee: wref<MeleeProjectile>;
    public let token: Int32;

    public func Call() -> Void {
        if IsDefined(this.melee) && this.melee.m_ttLaunchToken == this.token {
            this.melee.m_ttDespawnScheduled = false;
            this.melee.TryToReleaseProjectile();
        }
    }
}

@addMethod(MeleeProjectile)
public func TT_ScheduleDelayedDespawn(listener: ref<ThrowingMeleeReloadListener>) -> Bool {
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
    if !IsDefined(sys) {
        return false;
    }
    let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
    if !cfg.enabled || !cfg.delayKnifeDespawn || cfg.knifeDespawnDelaySec <= 0.05 {
        return false;
    }
    if this.m_wasPicked {
        return false;
    }
    if this.m_ttDespawnScheduled {
        return true;
    }

    // Отписываем старый слушатель отката оружия, чтобы повторный бросок этого же ножа не задел старую 3D-модель
    if IsDefined(this.m_weapon) && IsDefined(listener) {
        GameInstance.GetStatPoolsSystem(this.GetGame()).RequestUnregisteringListener(
            Cast<StatsObjectID>(this.m_weapon.GetEntityID()),
            gamedataStatPoolType.ThrowRecovery,
            listener
        );
    }

    // Скрываем иконку подбора [F], т.к. нож уже вернулся в руку и остаётся чисто визуально
    let disableInt = new InteractionSetEnableEvent();
    disableInt.enable = false;
    this.QueueEvent(disableInt);

    let cb = new TTDelayedDespawnCallback();
    cb.melee = this;
    cb.token = this.m_ttLaunchToken;
    // isAffectedByTimeDilation = false: реальные секунды, чтобы нож гарантированно оставался в кадре Kill-Cam
    this.m_ttDespawnDelayID = GameInstance.GetDelaySystem(this.GetGame()).DelayCallback(cb, cfg.knifeDespawnDelaySec, false);
    this.m_ttDespawnScheduled = true;
    return true;
}

@addMethod(MeleeProjectile)
public func TT_ConfigureRicochetEnergy() -> Void {
    if IsDefined(this.m_projectileComponent) {
        // Реалистичный энергичный рикошет ножа (сохраняет ~80% скорости) + кулдаун коллизии, чтобы не воткнулся сразу в ту же стену!
        this.m_projectileComponent.SetEnergyLossFactor(0.80, 0.80);
        this.m_projectileComponent.SetCollisionCooldown(0.06);
    }
}

@addMethod(MeleeProjectile)
public func TT_ConfigureButtBounceEnergy() -> Void {
    if IsDefined(this.m_projectileComponent) {
        this.m_projectileComponent.SetEnergyLossFactor(0.18, 0.18);
    }
}

@addMethod(MeleeProjectile)
public func TT_ResetCooldownModifier() -> Void {
    if this.m_ttCooldownModified && IsDefined(this.m_weapon) {
        let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGame());
        if IsDefined(sps) {
            sps.RequestResetingModifier(Cast<StatsObjectID>(this.m_weapon.GetEntityID()), gamedataStatPoolType.ThrowRecovery, gameStatPoolModificationTypes.Regeneration);
        }
        this.m_ttCooldownModified = false;
    }
}

@addMethod(MeleeProjectile)
private func TT_ApplyCooldownMultiplier(mult: Float) -> Void {
    if mult <= 1.01 || !IsDefined(this.m_weapon) {
        return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGame());
    if !IsDefined(sps) {
        return;
    }
    let weaponStatsID: StatsObjectID = Cast<StatsObjectID>(this.m_weapon.GetEntityID());
    sps.RequestResetingModifier(weaponStatsID, gamedataStatPoolType.ThrowRecovery, gameStatPoolModificationTypes.Regeneration);

    let mod: StatPoolModifier;
    if sps.GetModifier(weaponStatsID, gamedataStatPoolType.ThrowRecovery, gameStatPoolModificationTypes.Regeneration, mod) {
        if mod.valuePerSec > 0.0 {
            mod.valuePerSec = mod.valuePerSec / mult;
            sps.RequestSettingModifier(weaponStatsID, gamedataStatPoolType.ThrowRecovery, gameStatPoolModificationTypes.Regeneration, mod);
            this.m_ttCooldownModified = true;
        }
    }
}

@addMethod(MeleeProjectile)
private func TT_SetupLaunchPhysics(eventData: ref<gameprojectileShootEvent>) -> Void {
    if this.m_ttLaunchInitialized {
        return;
    }
    this.m_ttLaunchInitialized = true;
    this.m_ttLaunchPos = eventData.startPoint;
    this.m_ttEyeOrigin = eventData.startPoint;
    this.m_ttFirstTickPos = new Vector4(0.0, 0.0, 0.0, 0.0);
    this.m_ttLastPos = new Vector4(0.0, 0.0, 0.0, 0.0);
    this.m_ttTraveledDist = 0.0;
    this.m_ttDropped = false;
    this.m_ttButtRollDone = false;
    this.m_ttButtHit = false;
    this.m_ttButtImpactProcessed = false;
    this.m_ttAlertScheduled = false;
    this.m_ttWitnessScheduled = false;
    this.m_ttLongRangeScheduled = false;
    this.m_ttLaunchToken += 1;
    if this.m_ttDespawnScheduled {
        GameInstance.GetDelaySystem(this.GetGame()).CancelCallback(this.m_ttDespawnDelayID);
        this.m_ttDespawnScheduled = false;
    }
    this.m_ttWillDropAt1m = false;

    this.m_ttMeshSnapshots = TTMeshHelper.CaptureSnapshots(this);

    // Инициализируем начальное направление полёта из камеры (нужно для расчёта угла рикошета даже на короткой дистанции!)
    let ownerPlayer = this.m_user as PlayerPuppet;
    if IsDefined(ownerPlayer) {
        if !this.m_ttIsAxeRule {
            let sysAntiDodge: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
            if IsDefined(sysAntiDodge) {
                this.m_ttAntiDodgeSuppress = sysAntiDodge.BeginThrowAntiDodge(this.GetGame(), this.m_ttStyle);
            }
        }
        let cam: ref<FPPCameraComponent> = ownerPlayer.GetFPPCameraComponent();
        if IsDefined(cam) {
            let camMat: Matrix = cam.GetLocalToWorld();
            this.m_ttEyeOrigin = Matrix.GetTranslation(camMat);
            this.m_ttLastMoveDir = Vector4.Normalize(Matrix.GetDirectionVector(camMat));
        }
    }

    if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
        TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, -180.0);

        let maxD: Float = this.m_ttHalfSpinMaxDist > 0.5 ? this.m_ttHalfSpinMaxDist : 5.0;
        let player = this.m_user as PlayerPuppet;
        if IsDefined(player) {
            let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(this.GetGame());
            let targetDist: Float = 99.0;
            if IsDefined(ts) {
                let lookPos: Vector4 = ts.GetLookAtPosition(player, true, false);
                if !Vector4.IsZero(lookPos) {
                    targetDist = Vector4.Distance(this.m_ttEyeOrigin, lookPos);
                } else {
                    let q: TargetSearchQuery = TSQ_NPC();
                    q.testedSet = TargetingSet.Visible;
                    q.maxDistance = maxD + 0.5;
                    q.ignoreInstigator = true;
                    let angOut: EulerAngles;
                    let closeNpc: ref<GameObject> = ts.GetObjectClosestToCrosshair(player, angOut, q);
                    if IsDefined(closeNpc) && closeNpc.IsNPC() && (angOut.Yaw * angOut.Yaw + angOut.Pitch * angOut.Pitch) <= 100.0 {
                        targetDist = Vector4.Distance(this.m_ttEyeOrigin, closeNpc.GetWorldPosition() + new Vector4(0.0, 0.0, 1.35, 0.0));
                    }
                }
            }
            if targetDist > (maxD + 0.25) {
                this.m_ttWillDropAt1m = true;
            }
        }
    }
}

@wrapMethod(MeleeProjectile)
protected cb func OnProjectileInitialize(eventData: ref<gameprojectileSetUpEvent>) -> Bool {
    let ret: Bool = wrappedMethod(eventData);
    this.m_ttStyle = EThrowingStyle.Standard;
    this.m_ttIsAxeRule = false;
    this.m_ttCanRicochet = false;
    this.m_ttRicochetCount = 0;
    this.m_ttRicochetBouncePending = false;
    this.m_ttLastMoveDir = new Vector4(0.0, 1.0, 0.0, 0.0);
    this.m_ttTier = ECoolMasteryTier.Pro;
    this.m_ttHalfSpinMaxDist = 5.0;
    this.m_ttCooldownModified = false;
    this.m_ttLaunchInitialized = false;
    this.m_ttDropped = false;
    this.m_ttButtRollDone = false;
    this.m_ttButtHit = false;
    this.m_ttButtImpactProcessed = false;
    this.m_ttAlertScheduled = false;
    this.m_ttWitnessScheduled = false;
    this.m_ttLongRangeScheduled = false;
    this.m_ttSpentStamina = 0.0;
    this.m_ttAntiDodgeSuppress = false;
    this.m_ttHalfSpinMomentum = false;
    this.m_ttLaunchToken += 1;
    if this.m_ttDespawnScheduled {
        GameInstance.GetDelaySystem(this.GetGame()).CancelCallback(this.m_ttDespawnDelayID);
        this.m_ttDespawnScheduled = false;
    }

    if IsDefined(this.m_projectileCollisionEvaluator) {
        this.m_projectileCollisionEvaluator.m_ttMelee = this;
    }

    if IsDefined(eventData.owner) && eventData.owner.IsPlayer() {
        let player = eventData.owner as PlayerPuppet;
        let weapon = eventData.weapon as WeaponObject;
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
        if IsDefined(sys) {
            sys.RegisterPlayerProjectile(this);
            this.m_ttTier = sys.GetCoolTier(player);
            if sys.IsKnifeWeapon(weapon) {
                // Стили метания применяются строго только к ножам (Wea_Knife)
                this.m_ttStyle = sys.GetActiveStyle(player, weapon);
                this.m_ttHalfSpinMomentum = Equals(this.m_ttStyle, EThrowingStyle.HalfSpin)
                    && sys.GetConfig().halfSpinDashBonusDist > 0.05
                    && sys.IsPlayerDashingOrSliding(player);
                this.m_ttHalfSpinMaxDist = sys.GetEffectiveHalfSpinMaxDist(player, this.m_ttTier);
                this.m_ttCanRicochet = sys.CanUseRicochet(player, weapon);

                if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
                    this.TT_ApplyCooldownMultiplier(sys.GetHalfSpinCooldownMult(this.m_ttTier));
                    let cfgStam: ref<ThrowingTechConfig> = sys.GetConfig();
                    if cfgStam.halfSpinEnableStaminaCost {
                        let dashCost: Float = sys.GetPlayerDashStaminaCost(player);
                        if dashCost > 0.01 {
                            this.m_ttSpentStamina = dashCost;
                            PlayerStaminaHelpers.ModifyStamina(player, -dashCost, false);
                        }
                    }
                } else if Equals(this.m_ttStyle, EThrowingStyle.Rotational) {
                    this.TT_ApplyCooldownMultiplier(sys.GetRotationalCooldownMult(this.m_ttTier));
                } else if Equals(this.m_ttStyle, EThrowingStyle.ExtendedNoSpin) {
                    this.TT_ApplyCooldownMultiplier(sys.GetNoSpinCooldownMult(this.m_ttTier));
                    let cfgNoSpin: ref<ThrowingTechConfig> = sys.GetConfig();
                    if cfgNoSpin.noSpinEnableStaminaCost && cfgNoSpin.noSpinStaminaCostPct > 0 {
                        PlayerStaminaHelpers.ModifyStamina(player, -Cast<Float>(cfgNoSpin.noSpinStaminaCostPct), true);
                    }
                }
            } else if sys.IsAxeWeapon(weapon) {
                let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
                if cfg.enabled && cfg.enableAxeRotationalRule {
                    this.m_ttIsAxeRule = true;
                }
            }
        }
    }
    return ret;
}

@wrapMethod(MeleeProjectile)
protected func ExecuteParabolicLaunch(eventData: ref<gameprojectileShootEvent>) -> Void {
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
    let speedMult: Float = 1.0;
    if IsDefined(sys) {
        let cfgSpd: ref<ThrowingTechConfig> = sys.GetConfig();
        if this.m_ttIsAxeRule {
            speedMult = ClampF(cfgSpd.axeFlightSpeedMult, 0.40, 1.50);
        } else if Equals(this.m_ttStyle, EThrowingStyle.Rotational) {
            speedMult = ClampF(cfgSpd.rotationalKnifeSpeedMult, 0.40, 1.50);
        } else if Equals(this.m_ttStyle, EThrowingStyle.ExtendedNoSpin) {
            speedMult = ClampF(cfgSpd.noSpinPlusSpeedMult, 0.40, 1.50);
        } else if Equals(this.m_ttStyle, EThrowingStyle.Standard) && sys.IsKnifeWeapon(this.m_weapon as WeaponObject) {
            speedMult = ClampF(cfgSpd.standardKnifeSpeedMult, 0.40, 1.50);
        }
    }
    let hasCustomSpeed: Bool = AbsF(speedMult - 1.0) > 0.01;
    let isLongStyle: Bool = Equals(this.m_ttStyle, EThrowingStyle.Rotational) || Equals(this.m_ttStyle, EThrowingStyle.ExtendedNoSpin);
    let isMomentumHalfSpin: Bool = Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) && this.m_ttHalfSpinMomentum;
    if isLongStyle || this.m_ttCanRicochet || isMomentumHalfSpin || hasCustomSpeed {
        let rangeMult: Float = 1.0;
        if isLongStyle && IsDefined(sys) {
            rangeMult = Equals(this.m_ttStyle, EThrowingStyle.Rotational)
                ? sys.GetRotationalRangeMult(this.m_ttTier)
                : sys.GetNoSpinRangeMult(this.m_ttTier);
        } else if isMomentumHalfSpin {
            // Импульс броска в Рывке/подкате: нож летит энергичнее (~1.18x скорости)
            rangeMult = 1.38;
        }
        // Компенсируем гравитацию на speedMult^2, чтобы изменение скорости НЕ меняло дальность броска!
        let velMult: Float = SqrtF(rangeMult) * speedMult;
        let gravMult: Float = (speedMult * speedMult) / rangeMult;
        let gravitySimulation: Float = this.GetProjectileTweakDBFloatParameter("gravitySimulation") * this.m_gravitySimulationMult * gravMult;
        let startVelocity: Float = this.GetProjectileTweakDBFloatParameter("startVelocity") * velMult;
        // КРИТИЧНО: для рикошета ставим сохранение энергии 0.80 СРАЗУ при запуске (иначе ванильный 0.05 гасит нож в ноль у стены!)
        let energyLoss: Float = this.m_ttCanRicochet
            ? 0.80
            : this.GetProjectileTweakDBFloatParameter("energyLossFactorAfterCollision");
        this.GeneralLaunchSetup(eventData);
        this.ParabolicLaunch(eventData, gravitySimulation, startVelocity, energyLoss);
        if this.m_ttCanRicochet && IsDefined(this.m_projectileComponent) {
            this.m_projectileComponent.SetCollisionCooldown(0.05);
        }
        this.TT_SetupLaunchPhysics(eventData);
        return;
    }
    wrappedMethod(eventData);
    if NotEquals(this.m_ttStyle, EThrowingStyle.Standard) || this.m_ttIsAxeRule {
        this.TT_SetupLaunchPhysics(eventData);
    }
}

@wrapMethod(MeleeProjectile)
protected cb func OnShootTarget(eventData: ref<gameprojectileShootTargetEvent>) -> Bool {
    let customSpeed: Bool = false;
    let sysSpd: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
    if IsDefined(sysSpd) {
        let cfgSpd: ref<ThrowingTechConfig> = sysSpd.GetConfig();
        if this.m_ttIsAxeRule && AbsF(cfgSpd.axeFlightSpeedMult - 1.0) > 0.01 {
            customSpeed = true;
        } else if Equals(this.m_ttStyle, EThrowingStyle.Standard)
            && sysSpd.IsKnifeWeapon(this.m_weapon as WeaponObject)
            && AbsF(cfgSpd.standardKnifeSpeedMult - 1.0) > 0.01 {
            customSpeed = true;
        }
    }
    if NotEquals(this.m_ttStyle, EThrowingStyle.Standard) || this.m_ttCanRicochet || customSpeed {
        this.ExecuteParabolicLaunch(eventData);
        return true;
    }
    let ret: Bool = wrappedMethod(eventData);
    if this.m_ttIsAxeRule {
        this.TT_SetupLaunchPhysics(eventData);
    }
    return ret;
}

@wrapMethod(MeleeProjectile)
protected cb func OnTick(eventData: ref<gameprojectileTickEvent>) -> Bool {
    let ret: Bool = wrappedMethod(eventData);
    if (Equals(this.m_ttStyle, EThrowingStyle.Standard) && !this.m_ttCanRicochet && !this.m_ttIsAxeRule) || !this.m_isActive || this.m_projectileStopped {
        return ret;
    }

    let curPos: Vector4 = this.GetWorldPosition();
    if Vector4.IsZero(curPos) {
        return ret;
    }
    if Vector4.IsZero(this.m_ttFirstTickPos) {
        this.m_ttFirstTickPos = curPos;
        this.m_ttLastPos = curPos;
        // Учитываем путь от точки вылета до первого тика (без обрезки на 2 м, т.к. нож летит ~35 м/с!)
        let initStep: Float = !Vector4.IsZero(this.m_ttLaunchPos) ? Vector4.Distance(this.m_ttLaunchPos, curPos) : 0.0;
        this.m_ttTraveledDist = (initStep > 0.002 && initStep < 15.0) ? initStep : 0.0;
    } else {
        let stepVec: Vector4 = curPos - this.m_ttLastPos;
        let stepLen: Float = Vector4.Length(stepVec);
        if stepLen > 0.002 && stepLen < 12.0 {
            // Накапливаем реальную длину пути (включая траекторию после рикошета!)
            this.m_ttTraveledDist += stepLen;
            this.m_ttLastMoveDir = Vector4.Normalize(stepVec);
        }
        this.m_ttLastPos = curPos;
    }

    if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
        // Быстрый полуоборот (180° по часовой за 0.55 м): нож успевает полностью развернуться остриём вперёд!
        let halfSpinDist: Float = 0.55;
        if this.m_ttDropped || this.m_ttTraveledDist >= halfSpinDist {
            TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, 0.0);
        } else {
            let spinDeg: Float = ClampF((this.m_ttTraveledDist / halfSpinDist) * 180.0, 0.0, 180.0);
            let angleDeg: Float = -180.0 - spinDeg;
            TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, angleDeg);
        }

        if !this.m_ttDropped {
            let maxD: Float = this.m_ttHalfSpinMaxDist > 0.5 ? this.m_ttHalfSpinMaxDist : 5.0;
            if (this.m_ttWillDropAt1m && this.m_ttTraveledDist >= 1.0) || this.m_ttTraveledDist >= maxD {
                this.m_ttDropped = true;
                this.m_projectileComponent.ClearTrajectories();
                let dropParams: ref<ParabolicTrajectoryParams> = ParabolicTrajectoryParams.GetAccelVelParabolicParams(new Vector4(0.0, 0.0, -9.8, 0.0), 1.2, 0.0);
                this.m_projectileComponent.AddParabolic(dropParams);
            }
        }
    } else if Equals(this.m_ttStyle, EThrowingStyle.Rotational) || this.m_ttIsAxeRule {
        if !this.m_ttButtHit {
            let sysSpin: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
            let spinStep: Float = IsDefined(sysSpin) ? sysSpin.GetVisualSpinMetersPerRev(this.m_ttIsAxeRule) : 2.0;
            let angleDeg: Float = -(this.m_ttTraveledDist / spinStep) * 360.0;
            TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, angleDeg);
        }
    }

    return ret;
}

@wrapMethod(MeleeProjectile)
protected cb func OnCollision(eventData: ref<gameprojectileHitEvent>) -> Bool {
    // Опциональное подмагничивание рикошета к врагу (если включено в настройках)
    if this.m_ttRicochetBouncePending {
        this.m_ttRicochetBouncePending = false;
        let player = this.m_user as PlayerPuppet;
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
        if IsDefined(player) && IsDefined(sys) && sys.GetConfig().ricochetMagnetism && ArraySize(eventData.hitInstances) > 0 {
            let hitInst: gameprojectileHitInstance = eventData.hitInstances[0];
            let normal: Vector4 = Vector4.Normalize(Vector4.Vector3To4(hitInst.traceResult.normal));
            let inDir: Vector4 = Vector4.Length(hitInst.velocity) > 0.1
                ? Vector4.Normalize(hitInst.velocity)
                : Vector4.Normalize(this.m_ttLastMoveDir);
            let dotDN: Float = Vector4.Dot(inDir, normal);
            if dotDN < -0.01 {
                let reflDir: Vector4 = Vector4.Normalize(inDir - normal * (2.0 * dotDN));
                let magTarget: Vector4;
                if sys.FindRicochetMagnetTarget(player, hitInst.position, reflDir, 20.0, magTarget) {
                    let baseVel: Float = this.GetProjectileTweakDBFloatParameter("startVelocity") * 0.78;
                    if baseVel < 15.0 { baseVel = 24.0; }
                    let grav: Float = this.GetProjectileTweakDBFloatParameter("gravitySimulation") * this.m_gravitySimulationMult;
                    let params: ref<ParabolicTrajectoryParams> = ParabolicTrajectoryParams.GetVelTargetParabolicParams(magTarget, baseVel, 0.0);
                    this.m_projectileComponent.ClearTrajectories();
                    this.m_projectileComponent.AddParabolic(params);
                }
            }
        }
    }

    if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
        if this.m_ttDropped && !this.m_ttAlertScheduled {
            this.m_ttAlertScheduled = true;
            let player = this.m_user as PlayerPuppet;
            if IsDefined(player) && ArraySize(eventData.hitInstances) > 0 {
                let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
                let delaySec: Float = IsDefined(sys) ? sys.GetHalfSpinAlertDelay() : 2.0;
                let cb = new TTHalfSpinDropAlertCallback();
                cb.dropPos = eventData.hitInstances[0].position;
                cb.player = player;
                GameInstance.GetDelaySystem(this.GetGame()).DelayCallback(cb, delaySec, true);
            }
        }
    }

    let ret: Bool = wrappedMethod(eventData);

    // Мгновенно выравниваем 3D-модель ножа строго ОСТРИЁМ ВПЕРЁД (0°) при втыкании:
    // 1) Во «Вращательном» — если засчитано попадание остриём (не рукоятью!) и нож остановился/воткнулся
    // 2) В «Полуобороте» — при любом столкновении/падении, чтобы никогда не втыкался рукоятью!
    if ArraySize(this.m_ttMeshSnapshots) > 0 {
        if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
            TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, 0.0);
        } else if (Equals(this.m_ttStyle, EThrowingStyle.Rotational) || this.m_ttIsAxeRule) && !this.m_ttButtHit && this.m_projectileStopped {
            TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, 0.0);
        }
    }

    return ret;
}

@wrapMethod(MeleeProjectile)
protected cb func OnInteractionActivationEvent(evt: ref<InteractionActivationEvent>) -> Bool {
    // Возврат потраченной на бросок «Полуоборотом» выносливости при ручном подборе ножа!
    if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) && this.m_ttSpentStamina > 0.01 {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
        if IsDefined(sys) && sys.GetConfig().halfSpinRefundStaminaOnPickup {
            let activatorPlayer = evt.activator as PlayerPuppet;
            if !IsDefined(activatorPlayer) {
                activatorPlayer = this.m_user as PlayerPuppet;
            }
            if IsDefined(activatorPlayer) {
                PlayerStaminaHelpers.ModifyStamina(activatorPlayer, this.m_ttSpentStamina, false);
            }
        }
        this.m_ttSpentStamina = 0.0;
    }
    this.TT_ResetCooldownModifier();
    return wrappedMethod(evt);
}

@wrapMethod(MeleeProjectile)
public func TryToReleaseProjectile() -> Void {
    if this.m_ttDespawnScheduled {
        GameInstance.GetDelaySystem(this.GetGame()).CancelCallback(this.m_ttDespawnDelayID);
        this.m_ttDespawnScheduled = false;
    }
    // Сбрасываем поворот меша в исходное положение перед возвратом в ObjectPoolSystem,
    // чтобы следующий бросок из пула всегда стартовал с чистой ванильной ориентацией!
    if ArraySize(this.m_ttMeshSnapshots) > 0 {
        TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, 0.0);
    }
    this.TT_ResetCooldownModifier();
    wrappedMethod();
}

@wrapMethod(ThrowingMeleeReloadListener)
protected cb func OnStatPoolMaxValueReached(value: Float) -> Bool {
    if IsDefined(this.m_melee) {
        this.m_melee.TT_ResetCooldownModifier();
        if this.m_melee.TT_ScheduleDelayedDespawn(this) {
            return true;
        }
    }
    return wrappedMethod(value);
}

// ============================================================================
// 10. Обработка урона с учётом настроек и ранга Хладнокровия (DamageSystem)
// ============================================================================

@wrapMethod(DamageSystem)
private func ModifyHitData(hitEvent: ref<gameHitEvent>) -> Void {
    let npc = hitEvent.target as NPCPuppet;
    let instPlayer = hitEvent.attackData.GetInstigator() as PlayerPuppet;
    let weapon: ref<WeaponObject> = hitEvent.attackData.GetWeapon();
    let isThrownAtk: Bool = AttackData.IsThrown(hitEvent.attackData.GetAttackType());
    let proj = hitEvent.attackData.GetSource() as MeleeProjectile;

    let game: GameInstance;
    let sys: ref<ThrowingTechSystem>;
    if IsDefined(npc) {
        game = npc.GetGame();
        sys = ThrowingTechSystem.Get(game);
    }

    // Надёжный поиск активного MeleeProjectile: в 2.x GetSource() может вернуть WeaponObject/PlayerPuppet,
    // поэтому при isThrownAtk берём последний брошенный игроком снаряд для этого ножа!
    if !IsDefined(proj) && !hitEvent.projectionPipeline && isThrownAtk && IsDefined(instPlayer) && IsDefined(sys) {
        proj = sys.FindProjectileForWeapon(weapon);
    }

    // 1) Реакция свидетелей на убийство товарища метательным ножом/топором (ТОЛЬКО для реальных ударов, НЕ projectionPipeline!)
    if !hitEvent.projectionPipeline && isThrownAtk && IsDefined(npc) && IsDefined(instPlayer) && IsDefined(sys) {
        let alreadyWitness: Bool = IsDefined(proj) && proj.m_ttWitnessScheduled;
        if !alreadyWitness {
            let wCfg: ref<ThrowingTechConfig> = sys.GetConfig();
            if wCfg.enabled && wCfg.enableWitnessKillReaction && sys.IsKnifeWeapon(weapon) {
                if IsDefined(proj) {
                    proj.m_ttWitnessScheduled = true;
                }
                let wCb = new TTWitnessKillCallback();
                wCb.victim = npc;
                wCb.player = instPlayer;
                wCb.hitPos = hitEvent.hitPosition;
                wCb.radius = wCfg.witnessKillRadius;
                // Небольшая задержка 0.18 с, чтобы движок засчитал смерть/падение цели
                GameInstance.GetDelaySystem(game).DelayCallback(wCb, 0.18, true);
            }
        }
    }

    // Определяем стиль и дистанцию (работает и через proj, и через резервный запрос к ThrowingTechSystem!)
    let activeStyle: EThrowingStyle = EThrowingStyle.Standard;
    let isAxeRule: Bool = false;
    let activeTier: ECoolMasteryTier = ECoolMasteryTier.Pro;
    let launchOrigin: Vector4 = IsDefined(instPlayer) ? instPlayer.GetWorldPosition() : new Vector4(0.0, 0.0, 0.0, 0.0);
    let hitDist: Float = IsDefined(npc) && IsDefined(instPlayer)
        ? Vector4.Distance(instPlayer.GetWorldPosition(), npc.GetWorldPosition())
        : 0.0;

    if IsDefined(proj) {
        activeStyle = proj.m_ttStyle;
        isAxeRule = proj.m_ttIsAxeRule;
        activeTier = proj.m_ttTier;
        if !Vector4.IsZero(proj.m_ttLaunchPos) {
            launchOrigin = proj.m_ttLaunchPos;
        }
        let exactDist: Float = proj.TT_GetExactHitDist(hitEvent.hitPosition);
        if exactDist > 0.1 {
            hitDist = exactDist;
        } else if proj.m_ttTraveledDist > 0.2 {
            hitDist = proj.m_ttTraveledDist;
        }
    } else if isThrownAtk && IsDefined(instPlayer) && IsDefined(weapon) && IsDefined(sys) {
        activeTier = sys.GetCoolTier(instPlayer);
        if sys.IsKnifeWeapon(weapon) {
            activeStyle = sys.GetActiveStyle(instPlayer, weapon);
        } else if sys.IsAxeWeapon(weapon) && sys.GetConfig().enabled && sys.GetConfig().enableAxeRotationalRule {
            isAxeRule = true;
        }
    }

    if IsDefined(npc) && (IsDefined(proj) || (isThrownAtk && IsDefined(instPlayer))) && (NotEquals(activeStyle, EThrowingStyle.Standard) || isAxeRule) {
        if Equals(activeStyle, EThrowingStyle.HalfSpin) {
            let maxD: Float = IsDefined(proj) && proj.m_ttHalfSpinMaxDist > 0.5
                ? proj.m_ttHalfSpinMaxDist
                : (IsDefined(sys) ? sys.GetHalfSpinMaxDist(activeTier) : 5.0);
            let isDropped: Bool = IsDefined(proj) && proj.m_ttDropped;
            if isDropped || hitDist > (maxD + 0.35) {
                hitEvent.attackComputed.MultAttackValue(0.0);
                hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"TT_HalfSpinDropped");
                wrappedMethod(hitEvent);
                return;
            }

            let bossMult: Float = IsDefined(sys) ? sys.GetHalfSpinBossMult(activeTier) : 3.0;
            if npc.IsBoss() || npc.IsCharacterCyberpsycho() {
                wrappedMethod(hitEvent);
                hitEvent.attackComputed.MultAttackValue(bossMult);
                if !hitEvent.projectionPipeline && IsDefined(sys) && IsDefined(instPlayer) {
                    sys.PlayHalfSpinImpactFeedback(instPlayer);
                }
                return;
            }

            let rarity: gamedataNPCRarity = npc.GetNPCRarity();
            let isStrong: Bool = Equals(rarity, gamedataNPCRarity.Elite)
                || Equals(rarity, gamedataNPCRarity.Officer)
                || Equals(rarity, gamedataNPCRarity.MaxTac);

            if isStrong && Equals(activeTier, ECoolMasteryTier.Novice) {
                wrappedMethod(hitEvent);
                hitEvent.attackData.RemoveFlag(hitFlag.Kill);
                let maxHp: Float = GameInstance.GetStatPoolsSystem(game).GetStatPoolMaxPointValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health);
                if maxHp > 0.0 {
                    let halfHp: Float = maxHp * 0.50;
                    if hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health) < halfHp {
                        hitEvent.attackComputed.SetAttackValue(halfHp, gamedataDamageType.Physical);
                    }
                }
                if !hitEvent.projectionPipeline && IsDefined(sys) && IsDefined(instPlayer) {
                    sys.PlayHalfSpinImpactFeedback(instPlayer);
                }
                return;
            }

            // Гарантированный ваншот обычных и сильных врагов (до 3 полосок, включая полицию/элиту):
            // выставляем урон ПОСЛЕ wrappedMethod (после брони/резистов!), чтобы 100% убивало,
            // но сохраняло работу «Жонглёра», KnifeKillCam и предпросмотра урона на полоске HP!
            wrappedMethod(hitEvent);
            if !hitEvent.attackData.HasFlag(hitFlag.DealNoDamage) {
                let maxHpKill: Float = GameInstance.GetStatPoolsSystem(game).GetStatPoolMaxPointValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health);
                let killDmg: Float = maxHpKill > 1.0 ? (maxHpKill * 3.0) : 999999.0;
                if hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health) < killDmg {
                    hitEvent.attackComputed.SetAttackValue(killDmg, gamedataDamageType.Physical);
                }
                if !hitEvent.projectionPipeline && IsDefined(sys) && IsDefined(instPlayer) {
                    sys.PlayHalfSpinImpactFeedback(instPlayer);
                }
            }
            return;

        } else if !hitEvent.projectionPipeline && (Equals(activeStyle, EThrowingStyle.Rotational) || isAxeRule) {
            let isButtHit: Bool = false;
            if IsDefined(proj) {
                if !proj.m_ttButtRollDone {
                    proj.m_ttButtRollDone = true;
                    if IsDefined(sys) {
                        proj.m_ttButtHit = sys.RollRotationalButtHit(hitDist, activeTier, isAxeRule);
                    }
                }
                isButtHit = proj.m_ttButtHit;
            } else if IsDefined(sys) {
                isButtHit = sys.RollRotationalButtHit(hitDist, activeTier, isAxeRule);
            }

            if isButtHit {
                if IsDefined(proj) && proj.m_ttButtImpactProcessed {
                    hitEvent.attackComputed.MultAttackValue(0.0);
                    hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"TT_ButtBounceIgnore");
                    wrappedMethod(hitEvent);
                    return;
                }
                if IsDefined(proj) {
                    proj.m_ttButtImpactProcessed = true;
                }

                hitEvent.attackData.RemoveFlag(hitFlag.Kill);
                hitEvent.attackData.RemoveFlag(hitFlag.Headshot);
                hitEvent.attackData.RemoveFlag(hitFlag.CriticalHit);
                hitEvent.attackComputed.SetAttackValue(1.0, gamedataDamageType.Physical);
                wrappedMethod(hitEvent);

                if IsDefined(sys) {
                    sys.PlayButtHitFeedback(npc, instPlayer);
                }

                let blindID: TweakDBID = t"BaseStatusEffect.Blind";
                let crippleID: TweakDBID = IsDefined(sys) ? sys.GetLocomotionMalfunctionID() : t"BaseStatusEffect.CrippledLegLeft";
                StatusEffectHelper.ApplyStatusEffect(npc, blindID);
                StatusEffectHelper.ApplyStatusEffect(npc, crippleID);

                let stunDuration: Float = IsDefined(sys) ? sys.GetRotationalStunDurationForNPC(npc, activeTier) : 3.0;
                if isAxeRule {
                    stunDuration *= 1.5;
                }
                let cfgButt: ref<ThrowingTechConfig> = IsDefined(sys) ? sys.GetConfig() : null;
                let cb = new TTButtHitEndCallback();
                cb.target = npc;
                cb.player = instPlayer;
                cb.hitPos = hitEvent.hitPosition;
                cb.throwPos = launchOrigin;
                cb.longRangeTriggered = !isAxeRule
                    && IsDefined(cfgButt)
                    && cfgButt.enableLongRangeAlert
                    && hitDist >= cfgButt.longRangeAlertDist;
                cb.squadRadius = IsDefined(cfgButt) ? cfgButt.longRangeSquadRadius : 8.0;
                cb.blindID = blindID;
                cb.crippleID = crippleID;
                GameInstance.GetDelaySystem(game).DelayCallback(cb, stunDuration, true);
                return;
            }
        }

        // Баланс дальних бросков (СТРОГО только для «Вращательного» остриём и «Безоборотки+», НЕ для projectionPipeline!):
        if !hitEvent.projectionPipeline
            && (Equals(activeStyle, EThrowingStyle.Rotational) || Equals(activeStyle, EThrowingStyle.ExtendedNoSpin))
            && (!IsDefined(proj) || (!proj.m_ttButtHit && !proj.m_ttLongRangeScheduled))
        {
            if IsDefined(sys) && IsDefined(instPlayer) {
                let cfgLR: ref<ThrowingTechConfig> = sys.GetConfig();
                if cfgLR.enableLongRangeAlert && hitDist >= cfgLR.longRangeAlertDist {
                    if IsDefined(proj) {
                        proj.m_ttLongRangeScheduled = true;
                    }
                    let lrCb = new TTLongRangeAlertCallback();
                    lrCb.target = npc;
                    lrCb.player = instPlayer;
                    lrCb.throwPos = launchOrigin;
                    lrCb.squadRadius = cfgLR.longRangeSquadRadius;
                    // Задержка 0.08 с, чтобы движок успел определить, выжил ли враг после урона
                    GameInstance.GetDelaySystem(game).DelayCallback(lrCb, 0.08, true);
                }
            }
        }
    }

    wrappedMethod(hitEvent);
}
