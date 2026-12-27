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

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Основные настройки")
    @runtimeProperty("ModSettings.displayName", "Включить мод «Стили метания»")
    @runtimeProperty("ModSettings.description", "Добавляет стили метания ножей: Безоборотка, Полуоборот, Вращательное и Безоборотка+. Для каждой из 3 ячеек оружия можно настроить СВОЙ стиль прямо в колесе оружия (кнопки переключения гранат ◀/▶) или в бою быстрым двойным нажатием прицела (L2 / ПКМ). Ванильные перки (Жонглёр, возврат за крит/хэдшот, подбор с тела) не нарушаются. Автор: Илья Ульянов (khameleonium).")
    public let enabled: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Основные настройки")
    @runtimeProperty("ModSettings.displayName", "Авто-баланс от ранга Хладнокровия")
    @runtimeProperty("ModSettings.description", "ВКЛ (рекомендуется): ползунки ниже задают эталон для ранга «Профи» (Хладнокровие 9–14), а на «Новичке» (<9) штрафы усиливаются, на «Феномене» (15–19) и «Легенде» (20) — стили становятся ещё эффективнее. ВЫКЛ: используются ровно выставленные вами значения без привязки к Хладнокровию.")
    public let scaleWithCool: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Индикатор на экране")
    @runtimeProperty("ModSettings.displayName", "Показывать стиль над иконкой ножа")
    @runtimeProperty("ModSettings.description", "Отображает в правом нижнем углу над иконкой ножа стиль текущей ячейки и ваш ранг Хладнокровия.")
    public let showHudLabel: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Индикатор на экране")
    @runtimeProperty("ModSettings.displayName", "Высота надписи (Y)")
    @runtimeProperty("ModSettings.description", "Больше (например, 40, 80) — надпись поднимается ВЫШЕ. Меньше / в минус — опускается НИЖЕ. Применяется сразу без перезапуска игры!")
    @runtimeProperty("ModSettings.step", "2.0")
    @runtimeProperty("ModSettings.min", "-250.0")
    @runtimeProperty("ModSettings.max", "300.0")
    public let hudOffsetY: Float = 12.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Индикатор на экране")
    @runtimeProperty("ModSettings.displayName", "Позиция по горизонтали (X)")
    @runtimeProperty("ModSettings.description", "Больше (например, 80) — надпись сдвигается ЛЕВЕЕ от правого края. Меньше / в минус — ПРАВЕЕ. Применяется сразу без перезапуска игры!")
    @runtimeProperty("ModSettings.step", "2.0")
    @runtimeProperty("ModSettings.min", "-250.0")
    @runtimeProperty("ModSettings.max", "400.0")
    public let hudOffsetX: Float = 20.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Индикатор на экране")
    @runtimeProperty("ModSettings.displayName", "Размер шрифта надписи")
    @runtimeProperty("ModSettings.description", "Размер текста индикатора стиля над иконкой ножа (по умолчанию: 26). Применяется сразу без перезапуска игры!")
    @runtimeProperty("ModSettings.step", "1")
    @runtimeProperty("ModSettings.min", "14")
    @runtimeProperty("ModSettings.max", "44")
    public let hudFontSize: Int32 = 26;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Основные настройки")
    @runtimeProperty("ModSettings.displayName", "Топоры: расчёт лезвие/обух как во «Вращательном»")
    @runtimeProperty("ModSettings.description", "Стили метания работают строго на ножах (топоры сохраняют ванильное вращение, дальность и откат). Но если этот тумблер ВКЛ, для метательных топоров работает расчёт попадания по дистанции (нечётные — лезвие, чётные — рукоять/обух с отскоком и шоком, но длительность шока в 1.5 раза дольше, чем от ножа!).")
    public let enableAxeRotationalRule: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Основные настройки")
    @runtimeProperty("ModSettings.displayName", "Оставлять нож воткнутым после автовозврата")
    @runtimeProperty("ModSettings.description", "ВКЛ (по умолчанию): когда нож возвращается в руку (мгновенно от перка «Жонглёр» или по окончании таймера), его 3D-модель остаётся воткнутой во враге/поверхности ещё несколько секунд — работает ВСЕГДА (и с Kill-Cam, и без него). Сам откат в руке НЕ замедляется!")
    public let delayKnifeDespawn: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "Основные настройки")
    @runtimeProperty("ModSettings.displayName", "Время показа воткнутого ножа (сек)")
    @runtimeProperty("ModSettings.description", "Сколько реальных секунд модель ножа остаётся видимой после возврата в руку (не зависит от замедления времени, чтобы нож был виден весь крупный план Kill-Cam). Рекомендуется: 3.5 с.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.5")
    @runtimeProperty("ModSettings.max", "15.0")
    public let knifeDespawnDelaySec: Float = 3.5;

    // --- 1. Полуоборот ---

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "1. Полуоборот")
    @runtimeProperty("ModSettings.displayName", "Включить стиль «Полуоборот»")
    @runtimeProperty("ModSettings.description", "Ближний ударный стиль: нож выходит рукоятью вперёд и делает пол-оборота по часовой за 1.35 м. До лимита дистанции ваншотит врагов до 3 полосок (на Новичке у сильных снимает ~1.5 полосы / 50% HP), а боссам наносит повышенный урон. Бросок дальше лимита падает через 1 м и поднимает тревогу у ближайшего врага.")
    public let enableHalfSpin: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "1. Полуоборот")
    @runtimeProperty("ModSettings.displayName", "Дистанция полуоборота (м)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): 5.0 м. С авто-балансом: Новичок -1.0 м (4.0), Феномен +0.5 м (5.5), Легенда +1.0 м (6.0).")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "2.0")
    @runtimeProperty("ModSettings.max", "15.0")
    public let halfSpinMaxDist: Float = 5.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "1. Полуоборот")
    @runtimeProperty("ModSettings.displayName", "Урон по боссам (множитель)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): x3.0. С авто-балансом: Новичок -1.0 (x2.0), Феномен +0.5 (x3.5), Легенда +1.0 (x4.0).")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "6.0")
    public let halfSpinBossMult: Float = 3.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "1. Полуоборот")
    @runtimeProperty("ModSettings.displayName", "Откат возврата (множитель)")
    @runtimeProperty("ModSettings.description", "Во сколько раз дольше тикает обычный таймер возврата (Жонглёр и подбор с тела всегда мгновенны). Рекомендуется (Профи): x3.0. С авто-балансом: Новичок x4.0, Феномен x2.5, Легенда x2.0.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "6.0")
    public let halfSpinCooldownMult: Float = 3.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "1. Полуоборот")
    @runtimeProperty("ModSettings.displayName", "Задержка тревоги при падении (сек)")
    @runtimeProperty("ModSettings.description", "Сколько секунд даётся игроку, чтобы спрятаться после падения сорвавшегося ножа рядом с врагом. Рекомендуется: 2.0 с.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "5.0")
    public let halfSpinAlertDelay: Float = 2.0;

    // --- 2. Вращательное метание ---

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Включить стиль «Вращательное»")
    @runtimeProperty("ModSettings.description", "Нож вращается в полёте по часовой (1 оборот за 2 м). На нечётных дистанциях (3, 5, 7, 9... ±0.5 м) втыкается остриём с обычным уроном. На чётных (2, 4, 6, 8... ±0.5 м) бьёт рукоятью: нож отскакивает и падает на землю (как от машины), а враг получает «Перегрузку оптики» + «Нарушение моторики», затем переходит в поиск (на стыке ±0.1 м — 50/50).")
    public let enableRotational: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Дальность броска (множитель)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): x2.0. С авто-балансом: Новичок x1.5, Феномен x2.2, Легенда x2.5.")
    @runtimeProperty("ModSettings.step", "0.1")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let rotationalRangeMult: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Точность попадания остриём/рукоятью (%)")
    @runtimeProperty("ModSettings.description", "Вероятность попадания остриём на нечётных и рукоятью на чётных метрах. Рекомендуется (Профи): 80%. С авто-балансом: Новичок 65%, Феномен 85%, Легенда 90%.")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "50")
    @runtimeProperty("ModSettings.max", "100")
    public let rotationalPrimaryChance: Int32 = 80;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Шок рукоятью — обычные враги (сек)")
    @runtimeProperty("ModSettings.description", "Средняя длительность Перегрузки оптики + Нарушения моторики для обычных врагов (±0.5 с). Рекомендуется (Профи): 3.5 с (3.0–4.0 с). С авто-балансом: Новичок ~2.3 с, Феномен ~4.3 с, Легенда ~4.8 с.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "8.0")
    public let rotationalStunSec: Float = 3.5;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Шок рукоятью — сильные враги (% от базового)")
    @runtimeProperty("ModSettings.description", "Сильные враги (элита, офицеры, Макс-Так) быстрее оправляются от удара рукоятью. Рекомендуется: 55% (на Профи это ~1.7–2.2 с; на Новичке ~1.0–1.5 с).")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "20")
    @runtimeProperty("ModSettings.max", "100")
    public let rotationalStrongStunPct: Int32 = 55;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Шок рукоятью — боссы и киберпсихи (сек)")
    @runtimeProperty("ModSettings.description", "Короткое оглушение для боссов и киберпсихов (±0.25 с), чтобы не делать стиль имбой. Рекомендуется (Профи): 1.25 с (1.0–1.5 с). С авто-балансом: Новичок 0.75–1.1 с, Профи 1.0–1.5 с, Феномен 1.1–1.5 с, Легенда 1.2–1.5 с.")
    @runtimeProperty("ModSettings.step", "0.25")
    @runtimeProperty("ModSettings.min", "0.5")
    @runtimeProperty("ModSettings.max", "3.0")
    public let rotationalBossStunSec: Float = 1.25;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "2. Вращательное метание")
    @runtimeProperty("ModSettings.displayName", "Откат возврата (множитель)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): x1.0 (стандартный). С авто-балансом: Новичок x1.5, Профи и выше — x1.0.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let rotationalCooldownMult: Float = 1.0;

    // --- 3. Безоборотка+ ---

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "3. Безоборотка+")
    @runtimeProperty("ModSettings.displayName", "Включить стиль «Безоборотка+»")
    @runtimeProperty("ModSettings.description", "Усиленный прямой бросок на повышенную дистанцию за счёт более долгого обычного возврата ножа (Жонглёр и подбор с тела работают мгновенно).")
    public let enableExtendedNoSpin: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "3. Безоборотка+")
    @runtimeProperty("ModSettings.displayName", "Дальность броска (множитель)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): x2.0. С авто-балансом: Новичок x1.5, Феномен x2.2, Легенда x2.5.")
    @runtimeProperty("ModSettings.step", "0.1")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "4.0")
    public let noSpinRangeMult: Float = 2.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "3. Безоборотка+")
    @runtimeProperty("ModSettings.displayName", "Откат возврата (множитель)")
    @runtimeProperty("ModSettings.description", "Рекомендуется (Профи): x2.0. С авто-балансом: Новичок x3.0, Феномен x1.7, Легенда x1.5.")
    @runtimeProperty("ModSettings.step", "0.5")
    @runtimeProperty("ModSettings.min", "1.0")
    @runtimeProperty("ModSettings.max", "5.0")
    public let noSpinCooldownMult: Float = 2.0;

    // --- 4. Рикошет ножа (открывается на ранге «Легенда» — Хладнокровие 20) ---

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "4. Рикошет ножа (Легенда)")
    @runtimeProperty("ModSettings.displayName", "Включить рикошет ножа (Хладнокровие 20)")
    @runtimeProperty("ModSettings.description", "Открывается строго на ранге «Легенда» (20 Хладнокровия). Работает для всех стилей метания ножей (включая Полуоборот). При броске в твёрдую поверхность под пологим углом нож реально рикошетит (1 отскок); при ударе прямо в лоб — втыкается в стену.")
    public let enableRicochet: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "4. Рикошет ножа (Легенда)")
    @runtimeProperty("ModSettings.displayName", "Шлейф предпросмотра рикошета")
    @runtimeProperty("ModSettings.description", "ВЫКЛ (рекомендуется для реализма): рикошет без искусственной линии. ВКЛ: включает встроенный 3D-шлейф предпросмотра рикошета движка.")
    public let ricochetShowPreview: Bool = false;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "4. Рикошет ножа (Легенда)")
    @runtimeProperty("ModSettings.displayName", "Подмагничивание рикошета к врагу")
    @runtimeProperty("ModSettings.description", "ВЫКЛ (по умолчанию): чистая честная физика — угол падения равен углу отражения. ВКЛ: после отскока нож мягко доводится на ближайшего врага в узком конусе (~18°), как у Power-оружия.")
    public let ricochetMagnetism: Bool = false;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "4. Рикошет ножа (Легенда)")
    @runtimeProperty("ModSettings.displayName", "Макс. угол рикошета к поверхности (°)")
    @runtimeProperty("ModSettings.description", "Если угол удара к плоскости стены меньше или равен этому значению — нож рикошетит; если больше (удар в лоб) — втыкается. Рекомендуется: 60°.")
    @runtimeProperty("ModSettings.step", "5")
    @runtimeProperty("ModSettings.min", "25")
    @runtimeProperty("ModSettings.max", "85")
    public let ricochetMaxAngle: Int32 = 60;

    // --- 5. Баланс дальних бросков (только для «Вращательного» и «Безоборотки+») ---

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "5. Баланс дальних бросков")
    @runtimeProperty("ModSettings.displayName", "Реакция врагов на дальние попадания")
    @runtimeProperty("ModSettings.description", "Работает СТРОГО для стилей «Вращательное» и «Безоборотка+» (не мешает Silent Silencers на обычной Безоборотке и огнестреле). Если раненный с дальней дистанции враг выжил: на 1-м попадании он и напарники рядом оборачиваются к точке броска и появляется «глаз» (есть 2–3 с спрятаться/сменить позицию); на 2-м попадании с той же точки враг быстро раскрывает вас.")
    public let enableLongRangeAlert: Bool = true;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "5. Баланс дальних бросков")
    @runtimeProperty("ModSettings.displayName", "Дистанция срабатывания реакции (м)")
    @runtimeProperty("ModSettings.description", "Начиная с этой дистанции выживший враг обязательно реагирует на попадание из «Вращательного» или «Безоборотки+». Рекомендуется: 12 м.")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "5.0")
    @runtimeProperty("ModSettings.max", "35.0")
    public let longRangeAlertDist: Float = 12.0;

    @runtimeProperty("ModSettings.mod", "Стили метания")
    @runtimeProperty("ModSettings.category", "5. Баланс дальних бросков")
    @runtimeProperty("ModSettings.displayName", "Радиус реакции напарников (м)")
    @runtimeProperty("ModSettings.description", "В каком радиусе от раненого врага его напарники тоже слышат удар, оборачиваются в сторону броска и переходят в поиск (0 — реагирует только цель). Рекомендуется: 8 м.")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "20.0")
    public let longRangeSquadRadius: Float = 8.0;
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

public class ThrowingTechSystem extends ScriptableSystem {
    private let m_weaponRoster: wref<WeaponRosterGameController>;
    private let m_previewModsApplied: Bool;
    private let m_previewWeaponID: StatsObjectID;
    private let m_previewPlayerID: StatsObjectID;
    private let m_previewWeaponMods: array<ref<gameStatModifierData>>;
    private let m_previewPlayerMod: ref<gameStatModifierData>;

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

    public func GetCoolTier(player: ref<PlayerPuppet>) -> ECoolMasteryTier {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        if !cfg.scaleWithCool || !IsDefined(player) {
            return ECoolMasteryTier.Pro;
        }
        let devData: ref<PlayerDevelopmentData> = PlayerDevelopmentSystem.GetData(player);
        if !IsDefined(devData) {
            return ECoolMasteryTier.Pro;
        }
        let cool: Int32 = devData.GetAttributePoints(gamedataAttributeDataType.CoolAttributeData);
        if cool >= 20 { return ECoolMasteryTier.Legend; }
        if cool >= 15 { return ECoolMasteryTier.Phenom; }
        if cool >= 9  { return ECoolMasteryTier.Pro; }
        return ECoolMasteryTier.Novice;
    }

    public func GetTierTag(tier: ECoolMasteryTier) -> String {
        switch tier {
            case ECoolMasteryTier.Novice: return "НОВИЧОК";
            case ECoolMasteryTier.Pro:    return "ПРОФИ";
            case ECoolMasteryTier.Phenom: return "ФЕНОМЕН";
            case ECoolMasteryTier.Legend: return "ЛЕГЕНДА";
        }
    }

    // --- Параметры «Полуоборота» ---
    public func GetHalfSpinMaxDist(tier: ECoolMasteryTier) -> Float {
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let v: Float = cfg.halfSpinMaxDist;
        if cfg.scaleWithCool {
            switch tier {
                case ECoolMasteryTier.Novice: v -= 1.0; break;
                case ECoolMasteryTier.Phenom: v += 0.5; break;
                case ECoolMasteryTier.Legend: v += 1.0; break;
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
                case ECoolMasteryTier.Novice: v += 1.0; break;
                case ECoolMasteryTier.Phenom: v -= 0.3; break;
                case ECoolMasteryTier.Legend: v -= 0.5; break;
                default: break;
            }
        }
        return ClampF(v, 1.0, 10.0);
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
                    GameObject.PlaySoundEvent(player, n"ui_menu_hover");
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

    public func RollRotationalButtHit(hitDist: Float, tier: ECoolMasteryTier) -> Bool {
        let primaryChance: Float = this.GetRotationalPrimaryChance(tier);
        let frac: Float = hitDist - Cast<Float>(FloorF(hitDist));
        let tipChance: Float = primaryChance;

        if hitDist >= 0.4 && AbsF(frac - 0.5) <= 0.1 {
            tipChance = 0.50;
        } else {
            let nearestInt: Int32 = RoundMath(hitDist);
            if nearestInt <= 1 || (nearestInt % 2) == 1 {
                tipChance = primaryChance;
            } else {
                tipChance = 1.0 - primaryChance;
            }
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
        let cfg: ref<ThrowingTechConfig> = this.GetConfig();
        let tierSuffix: String = cfg.scaleWithCool ? (" [" + this.GetTierTag(tier) + "]") : "";
        switch style {
            case EThrowingStyle.HalfSpin:
                return "ПОЛУОБОРОТ (<= " + FloatToStringPrec(this.GetHalfSpinMaxDist(tier), 1) + " м)" + tierSuffix;
            case EThrowingStyle.Rotational:
                return "ВРАЩАТЕЛЬНОЕ (x" + FloatToStringPrec(this.GetRotationalRangeMult(tier), 1) + ")" + tierSuffix;
            case EThrowingStyle.ExtendedNoSpin:
                return "БЕЗОБОРОТКА+ (x" + FloatToStringPrec(this.GetNoSpinRangeMult(tier), 1) + ")" + tierSuffix;
            default:
                return "БЕЗОБОРОТКА" + tierSuffix;
        }
    }

    public func GetStyleShortDesc(style: EThrowingStyle, tier: ECoolMasteryTier) -> String {
        switch style {
            case EThrowingStyle.HalfSpin:
                return "До " + FloatToStringPrec(this.GetHalfSpinMaxDist(tier), 1) + " м: ваншот / x" + FloatToStringPrec(this.GetHalfSpinBossMult(tier), 1) + " боссам | откат x" + FloatToStringPrec(this.GetHalfSpinCooldownMult(tier), 1);
            case EThrowingStyle.Rotational:
                return "Дальн. x" + FloatToStringPrec(this.GetRotationalRangeMult(tier), 1) + " | 1 об./2м | остриё/шок " + IntToString(RoundMath(this.GetRotationalPrimaryChance(tier) * 100.0)) + "%";
            case EThrowingStyle.ExtendedNoSpin:
                return "Дальн. x" + FloatToStringPrec(this.GetNoSpinRangeMult(tier), 1) + " | откат x" + FloatToStringPrec(this.GetNoSpinCooldownMult(tier), 1);
            default:
                return "Стандартный бросок и откат игры";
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

public class TTLongRangeAlertHelper {
    public static func AlertSquadAround(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, throwPos: Vector4, radius: Float, escalateCombat: Bool) -> Void {
        if radius <= 0.1 || !IsDefined(npc) || !IsDefined(player) {
            return;
        }
        let squad: ref<SquadMemberBaseComponent> = npc.GetSquadMemberComponent();
        if !IsDefined(squad) {
            return;
        }
        let squadInterface: ref<SquadScriptInterface> = new SquadScriptInterface();
        if !squad.GetSquadInterface(squadInterface) {
            return;
        }
        let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
        if !IsDefined(broadcaster) {
            return;
        }
        let invData: stimInvestigateData;
        invData.distrationPoint = throwPos;
        invData.attackInstigator = player;
        invData.attackInstigatorPosition = throwPos;
        invData.revealsInstigatorPosition = escalateCombat;

        let npcPos: Vector4 = npc.GetWorldPosition();
        let radSq: Float = radius * radius;
        let members: array<wref<Entity>> = squadInterface.ListMembersWeak();
        let i: Int32 = 0;
        while i < ArraySize(members) {
            let ally = members[i] as NPCPuppet;
            if IsDefined(ally) && ally != npc && !ally.IsDead() && !ScriptedPuppet.IsDefeated(ally) {
                if Vector4.DistanceSquared(ally.GetWorldPosition(), npcPos) <= radSq {
                    NPCStatesComponent.AlertPuppet(ally);
                    broadcaster.SendDrirectStimuliToTarget(
                        player,
                        escalateCombat ? gamedataStimType.Combat : gamedataStimType.ProjectileDistraction,
                        ally,
                        invData
                    );
                }
            }
            i += 1;
        }
    }

    public static func TriggerLongRangeReaction(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>, throwPos: Vector4, squadRadius: Float, fromButtStunEnd: Bool) -> Void {
        if !IsDefined(npc) || !IsDefined(player) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
            return;
        }
        if npc.IsCrowd() || ScriptedPuppet.IsFriendlyTowardsPlayer(npc) {
            return;
        }

        let movedAway: Bool = npc.m_ttLongRangeHitCount > 0 && Vector4.Distance(throwPos, npc.m_ttLastThrowOrigin) >= 5.0;
        npc.m_ttLongRangeHitCount += 1;
        npc.m_ttLastThrowOrigin = throwPos;

        NPCStatesComponent.AlertPuppet(npc);

        let npcSense: ref<SenseComponent> = npc.GetSensesComponent();
        let playerSense: ref<SenseComponent> = player.GetSensesComponent();
        let isVisible: Bool = IsDefined(npcSense) && npcSense.IsAgentVisible(player);
        let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();

        let invData: stimInvestigateData;
        invData.distrationPoint = throwPos;
        invData.attackInstigator = player;
        invData.attackInstigatorPosition = throwPos;
        invData.revealsInstigatorPosition = false;

        if npc.m_ttLongRangeHitCount == 1 || fromButtStunEnd || (movedAway && !isVisible) {
            // 1-е попадание (или игрок грамотно сменил позицию в стелсе):
            // враг разворачивается строго в сторону броска, появляется «глаз» (2–3 с чтобы спрятаться)
            if IsDefined(broadcaster) {
                broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.ProjectileDistraction, npc, invData);
                broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.SoundDistraction, npc, invData);
            }
            if IsDefined(npcSense) && IsDefined(playerSense) {
                let bump: Float = fromButtStunEnd ? (isVisible ? 35.0 : 15.0) : 35.0;
                npcSense.AddDetection(playerSense, bump);
            }
            TTLongRangeAlertHelper.AlertSquadAround(npc, player, throwPos, squadRadius, false);
        } else {
            // 2-е+ попадание подряд по уже настороженному врагу с той же точки (или на виду):
            // резкий скачок «глаза» и эскалация в бой!
            let escalateCombat: Bool = false;
            if IsDefined(npcSense) && IsDefined(playerSense) {
                npcSense.AddDetection(playerSense, 68.0);
                if npcSense.GetDetection(player.GetEntityID()) >= 95.0 || npc.m_ttLongRangeHitCount >= 3 {
                    escalateCombat = true;
                }
            } else {
                escalateCombat = true;
            }

            if escalateCombat {
                invData.revealsInstigatorPosition = true;
                let tt: ref<TargetTrackingExtension>;
                if TargetTrackingExtension.Get(npc, tt) {
                    tt.AddThreat(player, true, throwPos, 0.0, -1.0, false);
                }
                if IsDefined(broadcaster) {
                    broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.Combat, npc, invData);
                }
                TTLongRangeAlertHelper.AlertSquadAround(npc, player, throwPos, squadRadius, true);
            } else {
                if IsDefined(broadcaster) {
                    broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.ProjectileDistraction, npc, invData);
                }
                TTLongRangeAlertHelper.AlertSquadAround(npc, player, throwPos, squadRadius, false);
            }
        }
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
    panel.SetSize(new Vector2(640.0, 124.0));
    panel.SetMargin(new inkMargin(0.0, 0.0, 0.0, 165.0));
    panel.SetVisible(false);

    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    bg.SetTintColor(new HDRColor(0.04, 0.06, 0.09, 0.90));
    bg.Reparent(panel);

    let accent = new inkRectangle();
    accent.SetAnchor(inkEAnchor.TopLeft);
    accent.SetSize(new Vector2(640.0, 4.0));
    accent.SetTintColor(new HDRColor(0.32, 0.92, 1.0, 0.95));
    accent.Reparent(panel);

    let hdr = new inkText();
    hdr.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    hdr.SetFontStyle(n"Semi-Bold");
    hdr.SetFontSize(22);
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
    styleTxt.SetAnchor(inkEAnchor.Centered);
    styleTxt.SetAnchorPoint(new Vector2(0.5, 0.5));
    styleTxt.SetMargin(new inkMargin(0.0, 2.0, 0.0, 0.0));
    styleTxt.SetFitToContent(true);
    styleTxt.Reparent(panel);

    let descTxt = new inkText();
    descTxt.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    descTxt.SetFontStyle(n"Medium");
    descTxt.SetFontSize(21);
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

    this.m_ttWheelHeader.SetText("СТИЛЬ МЕТАНИЯ — ЯЧЕЙКА " + IntToString(slotIdx + 1) + "  (сменить: ◀ / ▶)");
    this.m_ttWheelStyleText.SetText("◄   " + sys.GetStyleHudTag(style, tier) + "   ►");
    this.m_ttWheelStyleText.SetTintColor(color);
    this.m_ttWheelAccent.SetTintColor(color);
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
            if IsDefined(sys) && sys.IsKnifeWeapon(weapon) {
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
        return;
    }
    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(player.GetGame());
    if !IsDefined(sys) || !sys.HasAnyCustomEnabled() {
        this.m_ttRosterLabel.SetVisible(false);
        return;
    }
    let cfg: ref<ThrowingTechConfig> = sys.GetConfig();
    if !cfg.showHudLabel {
        this.m_ttRosterLabel.SetVisible(false);
        return;
    }
    let activeWeapon: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(player);
    if !sys.IsKnifeWeapon(activeWeapon) {
        this.m_ttRosterLabel.SetVisible(false);
        return;
    }

    let style: EThrowingStyle = sys.GetActiveStyle(player, activeWeapon);
    let tier: ECoolMasteryTier = sys.GetCoolTier(player);
    this.m_ttRosterLabel.SetFontSize(cfg.hudFontSize);
    this.m_ttRosterLabel.SetMargin(new inkMargin(0.0, -cfg.hudOffsetY, cfg.hudOffsetX, 0.0));
    this.m_ttRosterLabel.SetText(sys.GetStyleHudTag(style, tier));
    this.m_ttRosterLabel.SetTintColor(sys.GetStyleColor(style));
    this.m_ttRosterLabel.SetVisible(true);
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
            // Позиция надписи НАД иконками оружия/персонажа (привязка к правому верхнему углу блока):
            // new inkMargin(left, top, right, bottom)
            //   1-е (left)   — не влияет, оставить 0.0
            //   2-е (top)    — высота: меньше/в минус (-40.0) = ВЫШЕ, больше (+20.0) = НИЖЕ
            //   3-е (right)  — горизонталь: больше (80.0) = ЛЕВЕЕ, меньше/в минус = ПРАВЕЕ
            //   4-е (bottom) — не влияет, оставить 0.0
            lbl.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
            lbl.SetVisible(false);
            lbl.Reparent(parent);
            this.m_ttRosterLabel = lbl;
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
        if IsDefined(sys) && sys.CanUseRicochet(player, weapon) && sys.GetConfig().ricochetShowPreview {
            sys.EnableNativeRicochetPreview(player, weapon);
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
    }
    wrappedMethod(stateContext, scriptInterface);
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

        // 2) Отскок рукоятью во «Вращательном» и у топоров
        if Equals(this.m_ttMelee.m_ttStyle, EThrowingStyle.Rotational) || this.m_ttMelee.m_ttIsAxeRule {
            let npc = params.target as NPCPuppet;
            if IsDefined(npc) {
                if !this.m_ttMelee.m_ttButtRollDone {
                    this.m_ttMelee.m_ttButtRollDone = true;
                    let hitDist: Float = this.m_ttMelee.m_ttTraveledDist > 0.2
                        ? this.m_ttMelee.m_ttTraveledDist
                        : Vector4.Distance(this.m_ttMelee.m_ttLaunchPos, params.position);
                    let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.m_ttMelee.GetGame());
                    if IsDefined(sys) {
                        this.m_ttMelee.m_ttButtHit = sys.RollRotationalButtHit(hitDist, this.m_ttMelee.m_ttTier);
                    }
                }
                if this.m_ttMelee.m_ttButtHit {
                    this.m_ttMelee.TT_ConfigureButtBounceEnergy();
                    return gameprojectileOnCollisionAction.Bounce;
                }
            } else if this.m_ttMelee.m_ttButtHit && params.numBounces >= 1u {
                return gameprojectileOnCollisionAction.StopAndStick;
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
    this.m_ttFirstTickPos = new Vector4(0.0, 0.0, 0.0, 0.0);
    this.m_ttLastPos = new Vector4(0.0, 0.0, 0.0, 0.0);
    this.m_ttTraveledDist = 0.0;
    this.m_ttDropped = false;
    this.m_ttButtRollDone = false;
    this.m_ttButtHit = false;
    this.m_ttButtImpactProcessed = false;
    this.m_ttAlertScheduled = false;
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
        let cam: ref<FPPCameraComponent> = ownerPlayer.GetFPPCameraComponent();
        if IsDefined(cam) {
            this.m_ttLastMoveDir = Vector4.Normalize(Matrix.GetDirectionVector(cam.GetLocalToWorld()));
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
                let lookObj: ref<GameObject> = ts.GetLookAtObject(player, false, false);
                if IsDefined(lookObj) && lookObj.IsNPC() {
                    targetDist = Vector4.Distance(this.m_ttLaunchPos, lookObj.GetWorldPosition());
                } else {
                    let q: TargetSearchQuery = TSQ_NPC();
                    q.testedSet = TargetingSet.Visible;
                    q.maxDistance = maxD + 0.5;
                    q.ignoreInstigator = true;
                    let angOut: EulerAngles;
                    let closeNpc: ref<GameObject> = ts.GetObjectClosestToCrosshair(player, angOut, q);
                    if IsDefined(closeNpc) && closeNpc.IsNPC() && (angOut.Yaw * angOut.Yaw + angOut.Pitch * angOut.Pitch) <= 100.0 {
                        targetDist = Vector4.Distance(this.m_ttLaunchPos, closeNpc.GetWorldPosition());
                    } else {
                        let lookPos: Vector4 = ts.GetLookAtPosition(player, true, false);
                        if !Vector4.IsZero(lookPos) {
                            targetDist = Vector4.Distance(this.m_ttLaunchPos, lookPos);
                        }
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
            this.m_ttTier = sys.GetCoolTier(player);
            if sys.IsKnifeWeapon(weapon) {
                // Стили метания применяются строго только к ножам (Wea_Knife)
                this.m_ttStyle = sys.GetActiveStyle(player, weapon);
                this.m_ttHalfSpinMaxDist = sys.GetHalfSpinMaxDist(this.m_ttTier);
                this.m_ttCanRicochet = sys.CanUseRicochet(player, weapon);

                if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) {
                    this.TT_ApplyCooldownMultiplier(sys.GetHalfSpinCooldownMult(this.m_ttTier));
                } else if Equals(this.m_ttStyle, EThrowingStyle.Rotational) {
                    this.TT_ApplyCooldownMultiplier(sys.GetRotationalCooldownMult(this.m_ttTier));
                } else if Equals(this.m_ttStyle, EThrowingStyle.ExtendedNoSpin) {
                    this.TT_ApplyCooldownMultiplier(sys.GetNoSpinCooldownMult(this.m_ttTier));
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
    let isLongStyle: Bool = Equals(this.m_ttStyle, EThrowingStyle.Rotational) || Equals(this.m_ttStyle, EThrowingStyle.ExtendedNoSpin);
    if isLongStyle || this.m_ttCanRicochet {
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(this.GetGame());
        let rangeMult: Float = 1.0;
        if isLongStyle && IsDefined(sys) {
            rangeMult = Equals(this.m_ttStyle, EThrowingStyle.Rotational)
                ? sys.GetRotationalRangeMult(this.m_ttTier)
                : sys.GetNoSpinRangeMult(this.m_ttTier);
        }
        let velMult: Float = SqrtF(rangeMult);
        let gravMult: Float = 1.0 / rangeMult;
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
    if NotEquals(this.m_ttStyle, EThrowingStyle.Standard) {
        this.TT_SetupLaunchPhysics(eventData);
    } else if this.m_ttIsAxeRule {
        this.m_ttLaunchPos = eventData.startPoint;
    }
}

@wrapMethod(MeleeProjectile)
protected cb func OnShootTarget(eventData: ref<gameprojectileShootTargetEvent>) -> Bool {
    if NotEquals(this.m_ttStyle, EThrowingStyle.Standard) || this.m_ttCanRicochet {
        this.ExecuteParabolicLaunch(eventData);
        return true;
    }
    if this.m_ttIsAxeRule {
        this.m_ttLaunchPos = eventData.startPoint;
    }
    return wrappedMethod(eventData);
}

@wrapMethod(MeleeProjectile)
protected cb func OnTick(eventData: ref<gameprojectileTickEvent>) -> Bool {
    let ret: Bool = wrappedMethod(eventData);
    if (Equals(this.m_ttStyle, EThrowingStyle.Standard) && !this.m_ttCanRicochet) || !this.m_isActive || this.m_projectileStopped {
        return ret;
    }

    let curPos: Vector4 = this.GetWorldPosition();
    if Vector4.IsZero(curPos) {
        return ret;
    }
    if Vector4.IsZero(this.m_ttFirstTickPos) {
        this.m_ttFirstTickPos = curPos;
        this.m_ttLastPos = curPos;
        this.m_ttTraveledDist = 0.0;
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
        let halfSpinDist: Float = 1.35;
        let spinDeg: Float = ClampF((this.m_ttTraveledDist / halfSpinDist) * 180.0, 0.0, 180.0);
        let angleDeg: Float = -180.0 - spinDeg;
        TTMeshHelper.ApplySpinAngle(this.m_ttMeshSnapshots, angleDeg);

        if !this.m_ttDropped {
            let maxD: Float = this.m_ttHalfSpinMaxDist > 0.5 ? this.m_ttHalfSpinMaxDist : 5.0;
            if (this.m_ttWillDropAt1m && this.m_ttTraveledDist >= 1.0) || this.m_ttTraveledDist >= maxD {
                this.m_ttDropped = true;
                this.m_projectileComponent.ClearTrajectories();
                let dropParams: ref<ParabolicTrajectoryParams> = ParabolicTrajectoryParams.GetAccelVelParabolicParams(new Vector4(0.0, 0.0, -9.8, 0.0), 1.2, 0.0);
                this.m_projectileComponent.AddParabolic(dropParams);
            }
        }
    } else if Equals(this.m_ttStyle, EThrowingStyle.Rotational) {
        if !this.m_ttButtHit {
            let angleDeg: Float = -(this.m_ttTraveledDist / 2.0) * 360.0;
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

    if Equals(this.m_ttStyle, EThrowingStyle.HalfSpin) && this.m_ttDropped && !this.m_ttAlertScheduled {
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
    return wrappedMethod(eventData);
}

@wrapMethod(MeleeProjectile)
protected cb func OnInteractionActivationEvent(evt: ref<InteractionActivationEvent>) -> Bool {
    this.TT_ResetCooldownModifier();
    return wrappedMethod(evt);
}

@wrapMethod(MeleeProjectile)
public func TryToReleaseProjectile() -> Void {
    if this.m_ttDespawnScheduled {
        GameInstance.GetDelaySystem(this.GetGame()).CancelCallback(this.m_ttDespawnDelayID);
        this.m_ttDespawnScheduled = false;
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
    let proj = hitEvent.attackData.GetSource() as MeleeProjectile;
    let npc = hitEvent.target as NPCPuppet;

    if IsDefined(proj) && IsDefined(npc) && (NotEquals(proj.m_ttStyle, EThrowingStyle.Standard) || proj.m_ttIsAxeRule) {
        let game: GameInstance = npc.GetGame();
        let sys: ref<ThrowingTechSystem> = ThrowingTechSystem.Get(game);
        let hitDist: Float = proj.m_ttTraveledDist > 0.2
            ? proj.m_ttTraveledDist
            : Vector4.Distance(proj.m_ttLaunchPos, hitEvent.hitPosition);

        if Equals(proj.m_ttStyle, EThrowingStyle.HalfSpin) {
            let maxD: Float = proj.m_ttHalfSpinMaxDist > 0.5 ? proj.m_ttHalfSpinMaxDist : 5.0;
            if proj.m_ttDropped || hitDist > (maxD + 0.25) {
                hitEvent.attackComputed.MultAttackValue(0.0);
                hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"TT_HalfSpinDropped");
                wrappedMethod(hitEvent);
                return;
            }

            let bossMult: Float = IsDefined(sys) ? sys.GetHalfSpinBossMult(proj.m_ttTier) : 3.0;
            if npc.IsBoss() || npc.IsCharacterCyberpsycho() {
                wrappedMethod(hitEvent);
                hitEvent.attackComputed.MultAttackValue(bossMult);
                return;
            }

            let rarity: gamedataNPCRarity = npc.GetNPCRarity();
            let isStrong: Bool = Equals(rarity, gamedataNPCRarity.Elite)
                || Equals(rarity, gamedataNPCRarity.Officer)
                || Equals(rarity, gamedataNPCRarity.MaxTac);

            if isStrong && Equals(proj.m_ttTier, ECoolMasteryTier.Novice) {
                wrappedMethod(hitEvent);
                hitEvent.attackData.RemoveFlag(hitFlag.Kill);
                let maxHp: Float = GameInstance.GetStatPoolsSystem(game).GetStatPoolMaxPointValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health);
                if maxHp > 0.0 {
                    let halfHp: Float = maxHp * 0.50;
                    if hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health) < halfHp {
                        hitEvent.attackComputed.SetAttackValue(halfHp, gamedataDamageType.Physical);
                    }
                }
                return;
            }

            wrappedMethod(hitEvent);
            hitEvent.attackData.AddFlag(hitFlag.Kill, n"TT_HalfSpinOneShot");
            return;

        } else if Equals(proj.m_ttStyle, EThrowingStyle.Rotational) || proj.m_ttIsAxeRule {
            if !proj.m_ttButtRollDone {
                proj.m_ttButtRollDone = true;
                if IsDefined(sys) {
                    proj.m_ttButtHit = sys.RollRotationalButtHit(hitDist, proj.m_ttTier);
                }
            }

            if proj.m_ttButtHit {
                if proj.m_ttButtImpactProcessed {
                    hitEvent.attackComputed.MultAttackValue(0.0);
                    hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"TT_ButtBounceIgnore");
                    wrappedMethod(hitEvent);
                    return;
                }
                proj.m_ttButtImpactProcessed = true;

                hitEvent.attackData.RemoveFlag(hitFlag.Kill);
                hitEvent.attackData.RemoveFlag(hitFlag.Headshot);
                hitEvent.attackData.RemoveFlag(hitFlag.CriticalHit);
                hitEvent.attackComputed.SetAttackValue(1.0, gamedataDamageType.Physical);
                wrappedMethod(hitEvent);

                let blindID: TweakDBID = t"BaseStatusEffect.Blind";
                let crippleID: TweakDBID = IsDefined(sys) ? sys.GetLocomotionMalfunctionID() : t"BaseStatusEffect.CrippledLegLeft";
                StatusEffectHelper.ApplyStatusEffect(npc, blindID);
                StatusEffectHelper.ApplyStatusEffect(npc, crippleID);

                let stunDuration: Float = IsDefined(sys) ? sys.GetRotationalStunDurationForNPC(npc, proj.m_ttTier) : 3.0;
                if proj.m_ttIsAxeRule {
                    // Тяжёлый топор при ударе рукоятью/обухом оглушает в 1.5 раза дольше!
                    stunDuration *= 1.5;
                }
                let cfgButt: ref<ThrowingTechConfig> = IsDefined(sys) ? sys.GetConfig() : null;
                let cb = new TTButtHitEndCallback();
                cb.target = npc;
                cb.player = hitEvent.attackData.GetInstigator() as PlayerPuppet;
                cb.hitPos = hitEvent.hitPosition;
                cb.throwPos = proj.m_ttLaunchPos;
                cb.longRangeTriggered = !proj.m_ttIsAxeRule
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

        // Баланс дальних бросков (СТРОГО только для «Вращательного» остриём и «Безоборотки+»):
        // если враг выжил после попадания на дистанции >= longRangeAlertDist — реакция врага + напарников
        if (Equals(proj.m_ttStyle, EThrowingStyle.Rotational) || Equals(proj.m_ttStyle, EThrowingStyle.ExtendedNoSpin)) && !proj.m_ttButtHit {
            if IsDefined(sys) {
                let cfgLR: ref<ThrowingTechConfig> = sys.GetConfig();
                if cfgLR.enableLongRangeAlert && hitDist >= cfgLR.longRangeAlertDist {
                    let instPlayer = hitEvent.attackData.GetInstigator() as PlayerPuppet;
                    if IsDefined(instPlayer) {
                        let lrCb = new TTLongRangeAlertCallback();
                        lrCb.target = npc;
                        lrCb.player = instPlayer;
                        lrCb.throwPos = proj.m_ttLaunchPos;
                        lrCb.squadRadius = cfgLR.longRangeSquadRadius;
                        // Минимальная задержка 0.05 с, чтобы движок успел определить, выжил ли враг после урона
                        GameInstance.GetDelaySystem(game).DelayCallback(lrCb, 0.05, true);
                    }
                }
            }
        }
    }

    wrappedMethod(hitEvent);
}
