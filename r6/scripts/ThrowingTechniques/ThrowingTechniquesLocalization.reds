// ============================================================================
// ThrowingTechniquesLocalization — RU / EN локализация для Mod Settings (Codeware)
// Автор: Илья Ульянов (khameleonium)
// Автоматически отображает русский при языке интерфейса ru-ru и английский для всех остальных языков.
// ============================================================================

module ThrowingTechniques.Localization
import Codeware.Localization.*

public class ThrowingTechLocalizationProvider extends ModLocalizationProvider {
    public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
        switch language {
            case n"ru-ru": return new ThrowingTechRussian();
            case n"en-us": return new ThrowingTechEnglish();
            default:       return null;
        }
    }

    public func GetFallback() -> CName {
        return n"en-us";
    }
}

public class ThrowingTechRussian extends ModLocalizationPackage {
    protected func DefineTexts() {
        // Мод и категории
        this.Text("TT-Mod-Name", "Стили метания");
        this.Text("TT-Cat-General", "Основные настройки");
        this.Text("TT-Cat-Ricochet", "Рикошет ножа (Хладнокровие 20 — Легенда)");
        this.Text("TT-Cat-Reactions", "Реакции врагов (баланс)");
        this.Text("TT-Cat-HUD", "Индикатор на экране");
        this.Text("TT-Cat-HalfSpin", "Полуоборот");
        this.Text("TT-Cat-Rotational", "Вращательное метание");
        this.Text("TT-Cat-NoSpinPlus", "Безоборотка+");

        // 1. Основные настройки
        this.Text("TT-Opt-Enabled", "Включить мод «Стили метания»");
        this.Text("TT-Desc-Enabled", "Добавляет стили метания ножей: Безоборотка, Полуоборот, Вращательное и Безоборотка+. Для каждой из 3 ячеек оружия можно настроить СВОЙ стиль прямо в колесе оружия (кнопки переключения гранат ◀/▶) или в бою быстрым двойным нажатием прицела (L2 / ПКМ). Ванильные перки (Жонглёр, возврат за крит/хэдшот, подбор с тела) не нарушаются. Автор: Илья Ульянов (khameleonium).");

        this.Text("TT-Opt-ScaleWithCool", "Авто-баланс от уровня Хладнокровия");
        this.Text("TT-Desc-ScaleWithCool", "ВКЛ (рекомендуется): эффективность стилей растёт вместе с вашим атрибутом Хладнокровие (ранги: Новичок < 9, Профи 9–14, Феномен 15–19, Легенда = 20). Ползунки ниже задают эталон для «Профи». ВЫКЛ: используются ровно выставленные вами значения без привязки к Хладнокровию.");

        this.Text("TT-Opt-StdKnifeSpeed", "Безоборотка (стандарт): скорость полёта ножа (множитель)");
        this.Text("TT-Desc-StdKnifeSpeed", "Управляет скоростью полёта ножа в обычном стиле «Безоборотка» (гравитация компенсируется автоматически, поэтому ванильная дальность броска НЕ меняется). По умолчанию: x1.0. Значения 0.55–0.75 делают полёт более тяжёлым и реалистичным.");

        this.Text("TT-Opt-DoubleTapSwitch", "Переключение стиля двойным нажатием прицела");
        this.Text("TT-Desc-DoubleTapSwitch", "ВЫКЛ (по умолчанию): переключение работает ТОЛЬКО через колесо выбора оружия (Alt / LB / L1) — исключает случайные переключения при прицеливании в бою. ВКЛ: добавляет переключение в бою быстрым двойным нажатием прицела (ПКМ / L2). В обоих режимах стиль запоминается отдельно под каждый нож в его ячейке (1, 2, 3)!");

        this.Text("TT-Opt-AxeRule", "Иммерсивное метание топора");
        this.Text("TT-Desc-AxeRule", "ВКЛ (по умолчанию): в ванильной игре топор летит ровно без вращения. Этот режим добавляет метательным топорам реалистичное вращение в полёте по часовой стрелке (1 оборот за 2 м), расчёт попадания лезвием/рукоятью по дистанции (нечётные м — втыкается лезвием, чётные — отскакивает рукоятью с глухим ударом и шоком в 1.5 раза дольше ножа) и «Глазомер метателя» под прицелом. В ОТЛИЧИЕ от «Вращательного» стиля ножа: дальность, скорость полёта, откат возврата и поведение тревоги/стелса у топора остаются полностью ванильными (без 5-секундной тревоги, анти-уворота и бонусов).");

        this.Text("TT-Opt-DelayDespawn", "Оставлять нож воткнутым после автовозврата");
        this.Text("TT-Desc-DelayDespawn", "ВКЛ (по умолчанию): когда нож возвращается в руку (мгновенно от перка «Жонглёр» или по окончании таймера), его 3D-модель остаётся воткнутой во враге/поверхности ещё несколько секунд — работает ВСЕГДА (и с Kill-Cam, и без него). Сам откат в руке НЕ замедляется!");

        this.Text("TT-Opt-DespawnSec", "Время показа воткнутого ножа (сек)");
        this.Text("TT-Desc-DespawnSec", "Сколько реальных секунд модель ножа остаётся видимой после возврата в руку (не зависит от замедления времени, чтобы нож был виден весь крупный план Kill-Cam). Рекомендуется: 5.0 с.");

        this.Text("TT-Opt-SoundRumble", "Звуки и тактильная отдача (геймпад)");
        this.Text("TT-Desc-SoundRumble", "ВКЛ (по умолчанию): включает встроенные звуки игры и вибрацию геймпада при смене стиля, отказе броска из-за нехватки выносливости в «Безоборотке+», тупом ударе рукоятью во «Вращательном» и тяжёлом попадании «Полуоборотом».");

        // 2. Рикошет ножа
        this.Text("TT-Opt-Ricochet", "Включить рикошет ножа (Хладнокровие 20)");
        this.Text("TT-Desc-Ricochet", "Открывается строго на ранге «Легенда» (20 Хладнокровия). Работает для всех стилей метания ножей (включая Полуоборот). При броске в твёрдую поверхность под пологим углом нож реально рикошетит (1 отскок); при ударе прямо в лоб — втыкается в стену.");

        this.Text("TT-Opt-RicochetPreview", "Шлейф предпросмотра рикошета");
        this.Text("TT-Desc-RicochetPreview", "ВЫКЛ (рекомендуется для реализма): рикошет без искусственной линии. ВКЛ: включает встроенный 3D-шлейф предпросмотра рикошета движка.");

        this.Text("TT-Opt-RicochetMagnet", "Подмагничивание рикошета к врагу");
        this.Text("TT-Desc-RicochetMagnet", "ВЫКЛ (по умолчанию): чистая честная физика — угол падения равен углу отражения. ВКЛ: после отскока нож мягко доводится на ближайшего врага в узком конусе (~18°), как у Power-оружия.");

        this.Text("TT-Opt-RicochetAngle", "Макс. угол рикошета к поверхности (°)");
        this.Text("TT-Desc-RicochetAngle", "Если угол удара к плоскости стены меньше или равен этому значению — нож рикошетит; если больше (удар в лоб) — втыкается. Рекомендуется: 60°.");

        // 3. Реакции врагов
        this.Text("TT-Opt-LongRangeAlert", "Тревога при выживании («Вращательное» / «Безоборотка+»)");
        this.Text("TT-Desc-LongRangeAlert", "Спецправило для дальнобойных стилей («Вращательное» и «Безоборотка+») в обход модов зрения и Silent Silencers (на обычной Безоборотке и огнестреле НЕ действует!). Если враг выжил после попадания, он 100% замечает откуда прилетело и включает поиск (пока ищет ТОЛЬКО ОН один). У вас есть 5 с (настраивается), чтобы добить его или сменить позицию — если за это время враг не убит, включается ОБЩАЯ ТРЕВОГА (бой для всех вокруг).");

        this.Text("TT-Opt-LongRangeDist", "Мин. дистанция срабатывания правила (м)");
        this.Text("TT-Desc-LongRangeDist", "Начиная с этой дистанции выживший враг от «Вращательного» или «Безоборотки+» 100% замечает направление броска и запускает таймер общей тревоги (0 — на любой дистанции). Рекомендуется: 12 м.");

        this.Text("TT-Opt-LongRangeGrace", "Время до общей тревоги (сек)");
        this.Text("TT-Desc-LongRangeGrace", "Сколько секунд раненный враг ищет вас в одиночку (давая шанс добить его или сменить позицию). Если по истечении таймера враг всё ещё жив — включается общая тревога и полный бой! 0 — никогда не поднимать общую тревогу, ищет только сам раненый. Рекомендуется: 5.0 с.");

        this.Text("TT-Opt-LongRangeSquad", "Радиус общей тревоги (м)");
        this.Text("TT-Desc-LongRangeSquad", "В каком радиусе вокруг выжившего врага все его товарищи (плюс система безопасности базы) поднимаются в бой по истечении 5 секунд (0 — в бой переходит только сам раненый). Рекомендуется: 20 м.");

        this.Text("TT-Opt-LongRangeReloc", "Смещение для ухода из точки броска (м)");
        this.Text("TT-Desc-LongRangeReloc", "Если за 5 секунд вы не убили врага, но успели отойти в тени на это расстояние, общая тревога всё равно поднимется, но враги будут штурмовать старую точку броска, а не вашу новую позицию. Рекомендуется: 5 м.");

        this.Text("TT-Opt-WitnessKill", "Реакция свидетелей на убийство товарища");
        this.Text("TT-Desc-WitnessKill", "Работает для всех стилей метания в тандеме с Silent Silencers (без перенастройки). Если враг убит ножом на глазах у рядом стоящих соратников (поле зрения ±80° без стен), они переходят в тревогу и включают режим поиска! Позиция Ви при этом НЕ раскрывается автоматически. Можно выключить в любой момент прямо во время задания.");

        this.Text("TT-Opt-WitnessDist", "Дальность видимости убийства свидетелями (м)");
        this.Text("TT-Desc-WitnessDist", "На каком максимальном расстоянии соратники, смотрящие в сторону жертвы (без стен между ними), замечают её смерть от ножа и переходят в режим поиска. Рекомендуется: 12 м.");

        this.Text("TT-Opt-WitnessHear", "Слышимость падения тела за спиной (м)");
        this.Text("TT-Desc-WitnessHear", "На каком расстоянии соратник, стоящий спиной/боком (но без стены между вами), услышит глухой удар и падение убитого товарища. 0.0 — реагируют строго только если увидели глазами. Рекомендуется: 2.5 м.");

        this.Text("TT-Opt-WitnessMove", "Свидетели подходят осмотреть тело");
        this.Text("TT-Desc-WitnessMove", "ВКЛ (по умолчанию): свидетель прерывает разговор/патруль и подбегает к телу товарища. ВЫКЛ: враги переходят в тревогу и осматриваются без принудительной команды движения — полезно на заданиях со строгими скриптовыми точками NPC.");

        this.Text("TT-Opt-ReactNeutral", "Реакции для уличных банд и патрулей (жёлт./голуб.)");
        this.Text("TT-Desc-ReactNeutral", "ВКЛ (по умолчанию): реакции дальних бросков и свидетелей работают на ВСЕХ потенциальных врагах — включая уличные банды, патрули Баргеста в Пёсьем городе, NCPD и охрану с жёлтым/голубым маркером. ВЫКЛ: только на уже враждебных/агрессивных врагах (полезно, если на задании не хочется будить нейтральных NPC).");

        this.Text("TT-Opt-AntiDodge", "Снижать уворот боссов и врагов от ножей");
        this.Text("TT-Desc-AntiDodge", "ВКЛ (по умолчанию): боссам, киберпсихам и быстрым врагам с Керензиковым/Сандевистаном становится сложнее увернуться от выбранных ниже стилей метания (по умолчанию — «Полуоборот» и «Безоборотка+»). ВЫКЛ: враги и боссы уворачиваются как в оригинальной игре.");

        this.Text("TT-Opt-AntiDodgePct", "Снижение шанса уворота от ножа (%)");
        this.Text("TT-Desc-AntiDodgePct", "На сколько % снижается шанс уворота врагов и боссов, умеющих уклоняться от ножей, против включённых ниже стилей. По умолчанию: 80% (уворот сработает лишь ~1 раз из 5). 100% — увернуться вообще невозможно; 0% — ванильное поведение.");

        this.Text("TT-Opt-AntiDodgeHalf", "Анти-уворот: Полуоборот");
        this.Text("TT-Desc-AntiDodgeHalf", "ВКЛ (по умолчанию): снижает шанс уворота врагов и боссов от стиля «Полуоборот».");

        this.Text("TT-Opt-AntiDodgeNoSpinPlus", "Анти-уворот: Безоборотка+");
        this.Text("TT-Desc-AntiDodgeNoSpinPlus", "ВКЛ (по умолчанию): снижает шанс уворота врагов и боссов от стиля «Безоборотка+».");

        this.Text("TT-Opt-AntiDodgeRot", "Анти-уворот: Вращательное");
        this.Text("TT-Desc-AntiDodgeRot", "ВЫКЛ (по умолчанию): при включении снижает шанс уворота врагов и боссов от стиля «Вращательное».");

        this.Text("TT-Opt-AntiDodgeStd", "Анти-уворот: Безоборотка (стандарт)");
        this.Text("TT-Desc-AntiDodgeStd", "ВЫКЛ (по умолчанию): при включении снижает шанс уворота врагов и боссов от обычного стиля «Безоборотка».");

        // 4. Индикатор на экране
        this.Text("TT-Opt-ShowHud", "Показывать стиль над иконкой ножа");
        this.Text("TT-Desc-ShowHud", "Отображает в правом нижнем углу над иконкой ножа стиль текущей ячейки и ваш ранг Хладнокровия.");

        this.Text("TT-Opt-HudY", "Высота надписи (Y)");
        this.Text("TT-Desc-HudY", "Больше (в плюс) — надпись поднимается ВЫШЕ. Меньше (в минус) — опускается НИЖЕ. По умолчанию: 0.0 (оптимально над иконкой ножа). Применяется сразу без перезапуска игры!");

        this.Text("TT-Opt-HudX", "Позиция по горизонтали (X)");
        this.Text("TT-Desc-HudX", "Больше (например, 80) — надпись сдвигается ЛЕВЕЕ от правого края. Меньше / в минус — ПРАВЕЕ. Применяется сразу без перезапуска игры!");

        this.Text("TT-Opt-HudFont", "Размер шрифта надписи");
        this.Text("TT-Desc-HudFont", "Размер текста индикатора стиля над иконкой ножа (по умолчанию: 26). Применяется сразу без перезапуска игры!");

        this.Text("TT-Opt-Rangefinder", "Глазомер метателя (дистанция под прицелом)");
        this.Text("TT-Desc-Rangefinder", "ВКЛ (по умолчанию): во время прицеливания ножом показывает точную дистанцию до цели в метрах прямо под прицелом (исчезает сразу после отпускания прицела). Помогает точно чувствовать предел «Полуоборота» и чётные/нечётные метры во «Вращательном».");

        this.Text("TT-Opt-RangeHints", "Цветовые подсказки глазомера (лезвие/рукоять/предел)");
        this.Text("TT-Desc-RangeHints", "ВКЛ (по умолчанию): в «Полуобороте» зелёный = достанет, красный = сорвётся; во «Вращательном» голубой = лезвие, оранжевый = рукоять, жёлтый = стык 50/50. ВЫКЛ: показываются только нейтральные белые метры без подсказок (для хардкора).");

        // 5. Полуоборот
        this.Text("TT-Opt-HalfEnable", "Включить стиль «Полуоборот»");
        this.Text("TT-Desc-HalfEnable", "Ближний ударный стиль: нож выходит рукоятью вперёд и делает пол-оборота по часовой за ~0.55 м. До лимита дистанции ваншотит врагов до 3 полосок (на Новичке у сильных снимает ~1.5 полосы / 50% HP), а боссам наносит повышенный урон. Бросок дальше лимита падает через 1 м и поднимает тревогу у ближайшего врага.");

        this.Text("TT-Opt-HalfDist", "Дистанция полуоборота (м)");
        this.Text("TT-Desc-HalfDist", "Рассчитана под дистанцию способности «Рывок» (метнул → рывок → забрал нож → снова метнул!). Рекомендуется (Профи): 8.0 м. С авто-балансом: Новичок -1.5 м (6.5), Феномен +1.0 м (9.0), Легенда +2.0 м (10.0).");

        this.Text("TT-Opt-HalfDashBonus", "Инерция броска в Рывке/подкате (+м)");
        this.Text("TT-Desc-HalfDashBonus", "Бросок «Полуоборотом» прямо во время Рывка (Dash), воздушного рывка или подката получает импульс движения: эффективная дистанция увеличивается на указанное число метров, а нож летит быстрее. 0.0 — отключить бонус. По умолчанию: +2.0 м.");

        this.Text("TT-Opt-HalfBossMult", "Урон по боссам (множитель)");
        this.Text("TT-Desc-HalfBossMult", "Рекомендуется (Профи): x3.0. С авто-балансом: Новичок -1.0 (x2.0), Феномен +0.5 (x3.5), Легенда +1.0 (x4.0).");

        this.Text("TT-Opt-HalfCdMult", "Откат возврата (множитель)");
        this.Text("TT-Desc-HalfCdMult", "Увеличенный таймер обычного возврата мотивирует делать Рывок к телу и забирать нож вручную (Жонглёр и подбор с тела всегда мгновенны!). Рекомендуется (Профи): x4.5. С авто-балансом: Новичок x5.5, Феномен x4.0, Легенда x3.5.");

        this.Text("TT-Opt-HalfAlertDelay", "Задержка тревоги при падении (сек)");
        this.Text("TT-Desc-HalfAlertDelay", "Сколько секунд даётся игроку, чтобы спрятаться после падения сорвавшегося ножа рядом с врагом. Рекомендуется: 2.0 с.");

        this.Text("TT-Opt-HalfStamina", "Расход выносливости (как у «Рывка»)");
        this.Text("TT-Desc-HalfStamina", "ВКЛ (по умолчанию): бросок «Полуоборотом» тратит ровно столько же выносливости, сколько тратится у вашего персонажа на способность «Рывок» (динамически берётся из игры с учётом всех ваших перков Реакции и имплантов!). ВЫКЛ: бросок не тратит дополнительную выносливость.");

        this.Text("TT-Opt-HalfRefund", "Возврат выносливости при подборе ножа");
        this.Text("TT-Desc-HalfRefund", "ВКЛ (по умолчанию): если вы подобрали брошенный «Полуоборотом» нож вручную (например, сделав Рывок к телу врага), вам мгновенно восполняется ровно та выносливость, которая была потрачена на этот бросок! Пример: бросок (-20%) + Рывок (-20%) = -40%, подобрали нож → +20% выносливости обратно.");

        // 6. Вращательное метание
        this.Text("TT-Opt-RotEnable", "Включить стиль «Вращательное»");
        this.Text("TT-Desc-RotEnable", "Нож вращается в полёте по часовой (1 оборот за 2 м). На нечётных дистанциях (3, 5, 7, 9... ±0.5 м) втыкается остриём с обычным уроном. На чётных (2, 4, 6, 8... ±0.5 м) бьёт рукоятью: нож отскакивает и падает на землю (как от машины), а враг получает «Перегрузку оптики» + «Нарушение моторики», затем переходит в поиск (на стыке ±0.1 м — 50/50).");

        this.Text("TT-Opt-RotRange", "Дальность броска (множитель)");
        this.Text("TT-Desc-RotRange", "Рекомендуется (Профи): x2.0. С авто-балансом: Новичок x1.5, Феномен x2.2, Легенда x2.5.");

        this.Text("TT-Opt-RotChance", "Точность попадания остриём/рукоятью (%)");
        this.Text("TT-Desc-RotChance", "Вероятность попадания остриём на нечётных и рукоятью на чётных метрах. Рекомендуется (Профи): 80%. С авто-балансом: Новичок 65%, Феномен 85%, Легенда 90%.");

        this.Text("TT-Opt-RotStun", "Шок рукоятью — обычные враги (сек)");
        this.Text("TT-Desc-RotStun", "Средняя длительность Перегрузки оптики + Нарушения моторики для обычных врагов (±0.5 с). Рекомендуется (Профи): 3.5 с (3.0–4.0 с). С авто-балансом: Новичок ~2.3 с, Феномен ~4.3 с, Легенда ~4.8 с.");

        this.Text("TT-Opt-RotStrongPct", "Шок рукоятью — сильные враги (% от базового)");
        this.Text("TT-Desc-RotStrongPct", "Сильные враги (элита, офицеры, Макс-Так) быстрее оправляются от удара рукоятью. Рекомендуется: 55% (на Профи это ~1.7–2.2 с; на Новичке ~1.0–1.5 с).");

        this.Text("TT-Opt-RotBossStun", "Шок рукоятью — боссы и киберпсихи (сек)");
        this.Text("TT-Desc-RotBossStun", "Короткое оглушение для боссов и киберпсихов (±0.25 с), чтобы не делать стиль имбой. Рекомендуется (Профи): 1.25 с (1.0–1.5 с). С авто-балансом: Новичок 0.75–1.1 с, Профи 1.0–1.5 с, Феномен 1.1–1.5 с, Легенда 1.2–1.5 с.");

        this.Text("TT-Opt-RotCdMult", "Откат возврата (множитель)");
        this.Text("TT-Desc-RotCdMult", "Рекомендуется (Профи): x1.0 (стандартный). С авто-балансом: Новичок x1.5, Профи и выше — x1.0.");

        this.Text("TT-Opt-RotSpinMeters", "Нож: метров на 1 полный оборот");
        this.Text("TT-Desc-RotSpinMeters", "В реальности нож при броске делает 1 оборот за ~2–3 м, но в игре скорость броска в 3–4 раза выше (~35–55 м/с), поэтому 2.0 м/об. может выглядеть «вертолётным» даже в слоу-мо. Рекомендуемое значение 4.0 м делает визуальное вращение плавным и киношным, не меняя реалистичные правила попадания (если привязка ниже выключена).");

        this.Text("TT-Opt-RotSpinRules", "Привязать правила лезвие/рукоять и Глазомер к шагу вращения");
        this.Text("TT-Desc-RotSpinRules", "ВЫКЛ (по умолчанию): ползунки шага вращения меняют ТОЛЬКО визуал — правила попадания и Глазомер сохраняют реалистичный ритм нечётных/чётных метров (1, 3, 5... = лезвие; 2, 4, 6... = рукоять). ВКЛ: и физика лезвие/рукоять, и подсказки Глазомера пересчитываются точно под ваш шаг вращения (пол-оборота = половина значения ползунка)!");

        this.Text("TT-Opt-RotKnifeSpeed", "Нож: скорость полёта во Вращательном (множитель)");
        this.Text("TT-Desc-RotKnifeSpeed", "Управляет скоростью полёта ножа во «Вращательном» стиле (гравитация компенсируется автоматически, поэтому максимальная дальность броска НЕ уменьшается!). По умолчанию: x1.0. Значения 0.55–0.75 делают полёт и вращение более весомыми, реалистичными и лучше читаемыми в слоу-мо.");

        this.Text("TT-Opt-AxeSpinMeters", "Топор: метров на 1 полный оборот");
        this.Text("TT-Desc-AxeSpinMeters", "Отдельный шаг визуального вращения для режима «Иммерсивное метание топора» (влияет на правила и Глазомер топора, если включён тумблер привязки выше). Рекомендуется (по умолчанию): 4.0 м.");

        this.Text("TT-Opt-AxeSpeed", "Топор: скорость полёта (множитель)");
        this.Text("TT-Desc-AxeSpeed", "Управляет скоростью полёта метательного топора при включённом иммерсивном режиме (дальностью сохраняется ванильной за счёт авто-компенсации гравитации). По умолчанию: x1.0 (ваниль). Значения 0.55–0.75 придают топору приятный «тяжёлый» полёт.");

        // 7. Безоборотка+
        this.Text("TT-Opt-NoSpinEnable", "Включить стиль «Безоборотка+»");
        this.Text("TT-Desc-NoSpinEnable", "Усиленный прямой бросок на повышенную дистанцию за счёт более долгого обычного возврата ножа (Жонглёр и подбор с тела работают мгновенно).");

        this.Text("TT-Opt-NoSpinRange", "Дальность броска (множитель)");
        this.Text("TT-Desc-NoSpinRange", "Рекомендуется (Профи): x2.0. С авто-балансом: Новичок x1.5, Феномен x2.2, Легенда x2.5.");

        this.Text("TT-Opt-NoSpinSpeed", "Безоборотка+: скорость полёта ножа (множитель)");
        this.Text("TT-Desc-NoSpinSpeed", "Управляет скоростью полёта ножа в стиле «Безоборотка+» (гравитация компенсируется автоматически, поэтому дальность броска НЕ уменьшается!). По умолчанию: x1.0. Значения 0.55–0.75 делают полёт ножа более плавным и киношным.");

        this.Text("TT-Opt-NoSpinCdMult", "Откат возврата (множитель)");
        this.Text("TT-Desc-NoSpinCdMult", "Во сколько раз дольше тикает обычный таймер возврата (Жонглёр и подбор с тела всегда мгновенны). Рекомендуется (Профи): x4.0. С авто-балансом: Новичок x5.5, Феномен x3.5, Легенда x3.0.");

        this.Text("TT-Opt-NoSpinStamina", "Требовать и снимать выносливость при броске");
        this.Text("TT-Desc-NoSpinStamina", "ВКЛ (по умолчанию): усиленный дальний бросок «Безобороткой+» требует достаточного запаса выносливости и снимает заданный ниже процент (50%) при броске. Если текущая выносливость ниже порога — метнуть нож «Безобороткой+» невозможно, пока выносливость не восстановится. ВЫКЛ: бросок без ограничений по выносливости.");

        this.Text("TT-Opt-NoSpinStaminaPct", "Расход и мин. порог выносливости (%)");
        this.Text("TT-Desc-NoSpinStaminaPct", "Сколько % от макс. выносливости снимается за бросок «Безобороткой+» и какой минимум выносливости нужен, чтобы бросок вообще состоялся. Рекомендуется: 50%.");
    }
}

public class ThrowingTechEnglish extends ModLocalizationPackage {
    protected func DefineTexts() {
        // Mod & Categories
        this.Text("TT-Mod-Name", "Throwing Styles");
        this.Text("TT-Cat-General", "General Settings");
        this.Text("TT-Cat-Ricochet", "Knife Ricochet (Cool 20 — Legend)");
        this.Text("TT-Cat-Reactions", "Enemy Reactions (Balance)");
        this.Text("TT-Cat-HUD", "HUD & Rangefinder");
        this.Text("TT-Cat-HalfSpin", "Half-Spin");
        this.Text("TT-Cat-Rotational", "Rotational Throwing");
        this.Text("TT-Cat-NoSpinPlus", "No-Spin+");

        // 1. General Settings
        this.Text("TT-Opt-Enabled", "Enable Throwing Styles Mod");
        this.Text("TT-Desc-Enabled", "Adds 4 authentic knife-throwing styles: No-Spin (vanilla), Half-Spin, Rotational, and No-Spin+. Assign an independent style to each of your 3 weapon slots right in the Weapon Wheel (Alt / LB / L1 -> Q/E, scroll, or D-pad) or optionally via double-tap Aim. Fully compatible with vanilla perks (Juggler, crit/headshot returns, manual pickup). Author: Ilya Ulyanov (khameleonium).");

        this.Text("TT-Opt-ScaleWithCool", "Auto-Scale with Cool Attribute Level");
        this.Text("TT-Desc-ScaleWithCool", "ON (recommended): style effectiveness scales with your Cool attribute (ranks: Novice < 9, Pro 9–14, Phenom 15–19, Legend = 20). Sliders below set the Pro baseline. OFF: uses your exact slider values regardless of Cool.");

        this.Text("TT-Opt-StdKnifeSpeed", "No-Spin (Vanilla): Knife Flight Speed (Multiplier)");
        this.Text("TT-Desc-StdKnifeSpeed", "Controls physical flight speed of standard No-Spin knives while preserving vanilla throw range via gravity compensation. Default: x1.0. Lower values (0.55–0.75) create a heavier, more realistic throw.");

        this.Text("TT-Opt-DoubleTapSwitch", "Switch Style via Double-Tap Aim");
        this.Text("TT-Desc-DoubleTapSwitch", "OFF (default): style switching works ONLY in the Weapon Wheel (Alt / LB / L1) to prevent accidental switches in combat. ON: also lets you cycle styles mid-combat by quickly double-tapping Aim (RMB / L2). Per-slot memory works in both modes.");

        this.Text("TT-Opt-AxeRule", "Immersive Axe Throwing");
        this.Text("TT-Desc-AxeRule", "ON (default): vanilla axes fly straight without spinning. Adds realistic clockwise rotation (1 spin per 2 m), odd/even blade vs. handle impact physics (handle hits bounce off with a dull thud and 1.5x longer stun than knives), and the crosshair Rangefinder. Unlike Knife Rotational style, axe range, cooldown, and stealth/alert rules remain 100% vanilla.");

        this.Text("TT-Opt-DelayDespawn", "Keep Embedded Knives Visible After Return");
        this.Text("TT-Desc-DelayDespawn", "ON (default): when a knife returns to your hand (via Juggler or timer), its 3D model stays embedded in the target/surface for a few extra seconds — works both with and without Kill-Cam, without slowing down actual hand recovery!");

        this.Text("TT-Opt-DespawnSec", "Embedded Knife Visibility Duration (sec)");
        this.Text("TT-Desc-DespawnSec", "Real-time seconds the embedded knife model remains visible after returning to hand (unaffected by slow-mo so it stays visible during Kill-Cam). Recommended: 5.0 s.");

        this.Text("TT-Opt-SoundRumble", "Audio Cues & Gamepad Rumble");
        this.Text("TT-Desc-SoundRumble", "ON (default): plays native game sound effects and gamepad haptic feedback on style switch, No-Spin+ low-stamina block, Rotational handle-hit thud, and heavy Half-Spin impact.");

        // 2. Knife Ricochet
        this.Text("TT-Opt-Ricochet", "Enable Knife Ricochet (Cool 20)");
        this.Text("TT-Desc-Ricochet", "Unlocks strictly at Legend tier (Cool 20). Works across all knife styles (including Half-Spin). Shallow-angle throws bounce cleanly off solid surfaces (1 bounce); steep head-on hits stick into the wall.");

        this.Text("TT-Opt-RicochetPreview", "Ricochet Trajectory Preview Trail");
        this.Text("TT-Desc-RicochetPreview", "OFF (recommended for realism): ricochet relies on your judgment without an artificial line. ON: enables the engine's native 3D ricochet preview trail.");

        this.Text("TT-Opt-RicochetMagnet", "Ricochet Target Magnetism");
        this.Text("TT-Desc-RicochetMagnet", "OFF (default): pure honest bounce physics (angle of incidence = angle of reflection). ON: softly magnetizes bounced knives toward the nearest enemy within a narrow ~18° cone (Power-weapon style).");

        this.Text("TT-Opt-RicochetAngle", "Max Ricochet Surface Angle (°)");
        this.Text("TT-Desc-RicochetAngle", "Throws hitting a surface at or below this angle bounce; steeper head-on impacts stick. Recommended: 60°.");

        // 3. Enemy Reactions
        this.Text("TT-Opt-LongRangeAlert", "Long-Range Survivor Alert (Rotational / No-Spin+)");
        this.Text("TT-Desc-LongRangeAlert", "Special balance rule for long-range styles (Rotational & No-Spin+) that bypasses vision/stealth mods (does NOT affect vanilla No-Spin or firearms). If an enemy survives a long hit, ONLY that wounded enemy immediately spots the throw direction and hunts you. You have 5 s (configurable) to finish them or relocate — if they still live after the timer, a FULL SQUAD ALARM triggers.");

        this.Text("TT-Opt-LongRangeDist", "Min Distance for Survivor Alert (m)");
        this.Text("TT-Desc-LongRangeDist", "Minimum distance at which a surviving Rotational or No-Spin+ hit triggers the 5-second alert timer (0 = any distance). Recommended: 12 m.");

        this.Text("TT-Opt-LongRangeGrace", "Grace Window Before Full Alarm (sec)");
        this.Text("TT-Desc-LongRangeGrace", "Seconds the wounded enemy searches alone (giving you a window to finish them or reposition). If still alive when time expires, full combat alarm triggers! 0 = never escalate to squad alarm. Recommended: 5.0 s.");

        this.Text("TT-Opt-LongRangeSquad", "Squad Alarm Radius (m)");
        this.Text("TT-Desc-LongRangeSquad", "Radius around the surviving enemy within which allies (and local security) enter combat when the 5 s timer expires (0 = only the wounded enemy). Recommended: 20 m.");

        this.Text("TT-Opt-LongRangeReloc", "Relocation Distance to Break Track (m)");
        this.Text("TT-Desc-LongRangeReloc", "If you fail to kill the target within 5 s but slip away in stealth by at least this distance, enemies still enter alarm but storm your OLD throw position instead of knowing your new spot. Recommended: 5 m.");

        this.Text("TT-Opt-WitnessKill", "Witness Reaction to Ally Kills");
        this.Text("TT-Desc-WitnessKill", "Works alongside Silent Silencers across all throwing styles without reconfiguration. If you kill an enemy with a knife in clear view of nearby allies (±80° FOV, unobstructed), witnesses enter Alerted search mode without telepathically revealing V. Can be toggled mid-mission.");

        this.Text("TT-Opt-WitnessDist", "Witness Visual Sight Range (m)");
        this.Text("TT-Desc-WitnessDist", "Max distance at which allies looking toward the victim (with clear line-of-sight) notice a knife kill and begin searching. Recommended: 12 m.");

        this.Text("TT-Opt-WitnessHear", "Close Body-Drop Hearing Radius (m)");
        this.Text("TT-Desc-WitnessHear", "Distance at which an ally facing away (no wall between) hears the thud and body fall of a killed comrade. 0.0 = visual line-of-sight only. Recommended: 2.5 m.");

        this.Text("TT-Opt-WitnessMove", "Witnesses Walk Over to Inspect Body");
        this.Text("TT-Desc-WitnessMove", "ON (default): witnesses break idle/patrol to move toward the fallen body. OFF: witnesses enter alerted search in place without forced movement commands (useful on heavily scripted quests).");

        this.Text("TT-Opt-ReactNeutral", "Include Street Gangs & Patrols (Yellow/Blue)");
        this.Text("TT-Desc-ReactNeutral", "ON (default): long-range and witness reactions apply to ALL potential hostiles — street gangs, Dogtown Barghest patrols, NCPD, and guards. OFF: already-hostile/aggressive enemies only.");

        this.Text("TT-Opt-AntiDodge", "Reduce Boss & Enemy Knife Dodging");
        this.Text("TT-Desc-AntiDodge", "ON (default): makes it much harder for bosses, cyberpsychos, and Sandevistan/Kerenzikov enemies to dodge selected throwing styles (default: Half-Spin and No-Spin+). OFF: vanilla dodging.");

        this.Text("TT-Opt-AntiDodgePct", "Enemy Dodge Chance Reduction (%)");
        this.Text("TT-Desc-AntiDodgePct", "Percentage reduction to knife-dodge chance on enabled styles. Default: 80% (~1 in 5 dodges succeed). 100% = undodgeable; 0% = vanilla.");

        this.Text("TT-Opt-AntiDodgeHalf", "Anti-Dodge: Half-Spin");
        this.Text("TT-Desc-AntiDodgeHalf", "ON (default): reduces enemy/boss dodge chance against Half-Spin throws.");

        this.Text("TT-Opt-AntiDodgeNoSpinPlus", "Anti-Dodge: No-Spin+");
        this.Text("TT-Desc-AntiDodgeNoSpinPlus", "ON (default): reduces enemy/boss dodge chance against No-Spin+ throws.");

        this.Text("TT-Opt-AntiDodgeRot", "Anti-Dodge: Rotational");
        this.Text("TT-Desc-AntiDodgeRot", "OFF (default): when enabled, reduces enemy/boss dodge chance against Rotational throws.");

        this.Text("TT-Opt-AntiDodgeStd", "Anti-Dodge: No-Spin (Vanilla)");
        this.Text("TT-Desc-AntiDodgeStd", "OFF (default): when enabled, reduces enemy/boss dodge chance against standard No-Spin throws.");

        // 4. HUD & Rangefinder
        this.Text("TT-Opt-ShowHud", "Show Active Style Above Knife Icon");
        this.Text("TT-Desc-ShowHud", "Displays the active weapon slot's throwing style and your Cool mastery tier above the weapon icon in the bottom-right corner.");

        this.Text("TT-Opt-HudY", "Label Vertical Offset (Y)");
        this.Text("TT-Desc-HudY", "Higher (positive) moves the label UP; lower (negative) moves it DOWN. Default: 0.0. Updates live without restarting the game!");

        this.Text("TT-Opt-HudX", "Label Horizontal Offset (X)");
        this.Text("TT-Desc-HudX", "Higher (e.g. 80) shifts the label LEFT from the screen edge; lower/negative shifts RIGHT. Updates live without restarting!");

        this.Text("TT-Opt-HudFont", "Label Font Size");
        this.Text("TT-Desc-HudFont", "Font size of the active style indicator above the knife icon (default: 26). Updates live without restarting!");

        this.Text("TT-Opt-Rangefinder", "Thrower's Rangefinder (Under Crosshair)");
        this.Text("TT-Desc-Rangefinder", "ON (default): shows exact distance in meters under the crosshair while aiming a knife or immersive axe (hides immediately when you release aim). Helps judge Half-Spin reach and Rotational odd/even meters.");

        this.Text("TT-Opt-RangeHints", "Color-Coded Rangefinder Hints (Blade/Handle/Limit)");
        this.Text("TT-Desc-RangeHints", "ON (default): Half-Spin green = in range, red = out of range; Rotational cyan = blade, orange = handle, yellow = 50/50 zone. OFF: neutral white distance only (hardcore mode).");

        // 5. Half-Spin
        this.Text("TT-Opt-HalfEnable", "Enable Half-Spin Style");
        this.Text("TT-Desc-HalfEnable", "High-impact close-quarters style: knife leaves handle-first and snaps 180° clockwise into the blade over ~0.55 m. Within max range it one-shots enemies up to 3 health bars (Novice deals ~50% HP to elites) and deals bonus damage to bosses. Throws beyond max range drop at 1 m and alert nearby enemies.");

        this.Text("TT-Opt-HalfDist", "Half-Spin Max Range (m)");
        this.Text("TT-Desc-HalfDist", "Tuned to match Dash distance (throw -> Dash -> pick up knife -> throw again!). Recommended (Pro): 8.0 m. With auto-scaling: Novice 6.5 m, Phenom 9.0 m, Legend 10.0 m.");

        this.Text("TT-Opt-HalfDashBonus", "Dash / Slide Momentum Bonus (+m)");
        this.Text("TT-Desc-HalfDashBonus", "Throwing Half-Spin mid-Dash, Air Dash, or Slide adds momentum: extends effective range by this amount and increases throw speed. 0.0 = disabled. Default: +2.0 m.");

        this.Text("TT-Opt-HalfBossMult", "Boss Damage Multiplier");
        this.Text("TT-Desc-HalfBossMult", "Recommended (Pro): x3.0. With auto-scaling: Novice x2.0, Phenom x3.5, Legend x4.0.");

        this.Text("TT-Opt-HalfCdMult", "Return Cooldown Multiplier");
        this.Text("TT-Desc-HalfCdMult", "Longer passive return timer encourages Dashing in to manually retrieve your blade (Juggler & manual pickup are always instant!). Recommended (Pro): x4.5 (Novice x5.5, Phenom x4.0, Legend x3.5).");

        this.Text("TT-Opt-HalfAlertDelay", "Failed-Throw Drop Alert Delay (sec)");
        this.Text("TT-Desc-HalfAlertDelay", "Seconds to hide after an out-of-range knife drops near an enemy before they investigate. Recommended: 2.0 s.");

        this.Text("TT-Opt-HalfStamina", "Stamina Cost (Matches Your Dash Cost)");
        this.Text("TT-Desc-HalfStamina", "ON (default): each Half-Spin throw dynamically costs the exact same stamina as your character's Dash (respecting all Reflexes perks and cyberware!). OFF: no extra stamina cost.");

        this.Text("TT-Opt-HalfRefund", "Refund Stamina on Manual Knife Pickup");
        this.Text("TT-Desc-HalfRefund", "ON (default): manually picking up a knife thrown with Half-Spin (e.g. after Dashing to the body) instantly refunds the exact stamina spent on that throw!");

        // 6. Rotational Throwing
        this.Text("TT-Opt-RotEnable", "Enable Rotational Style");
        this.Text("TT-Desc-RotEnable", "Knife spins clockwise in flight (1 full rotation per 2 m). Odd distances (3, 5, 7, 9... ±0.5 m) stick blade-first for full damage. Even distances (2, 4, 6, 8... ±0.5 m) strike handle-first: the knife bounces off and enemies suffer Reboot Optics + Cripple Movement stun before searching (boundary ±0.1 m = 50/50).");

        this.Text("TT-Opt-RotRange", "Throw Range Multiplier");
        this.Text("TT-Desc-RotRange", "Recommended (Pro): x2.0. With auto-scaling: Novice x1.5, Phenom x2.2, Legend x2.5.");

        this.Text("TT-Opt-RotChance", "Blade / Handle Zone Accuracy (%)");
        this.Text("TT-Desc-RotChance", "Probability of blade-hit on odd meters and handle-hit on even meters. Recommended (Pro): 80% (Novice 65%, Phenom 85%, Legend 90%).");

        this.Text("TT-Opt-RotStun", "Handle-Hit Stun — Regular Enemies (sec)");
        this.Text("TT-Desc-RotStun", "Average Reboot Optics + Cripple Movement stun duration on regular enemies (±0.5 s). Recommended (Pro): 3.5 s (Novice ~2.3 s, Phenom ~4.3 s, Legend ~4.8 s).");

        this.Text("TT-Opt-RotStrongPct", "Handle-Hit Stun — Strong Enemies (% of Base)");
        this.Text("TT-Desc-RotStrongPct", "Elites, Officers, and MaxTac recover faster from handle strikes. Recommended: 55% (~1.7–2.2 s at Pro).");

        this.Text("TT-Opt-RotBossStun", "Handle-Hit Stun — Bosses & Cyberpsychos (sec)");
        this.Text("TT-Desc-RotBossStun", "Brief stagger/stun for bosses and cyberpsychos (±0.25 s) to stay balanced. Recommended (Pro): 1.25 s (1.0–1.5 s).");

        this.Text("TT-Opt-RotCdMult", "Return Cooldown Multiplier");
        this.Text("TT-Desc-RotCdMult", "Recommended (Pro): x1.0 (vanilla). With auto-scaling: Novice x1.5, Pro+ x1.0.");

        this.Text("TT-Opt-RotSpinMeters", "Knife: Meters per Full Rotation");
        this.Text("TT-Desc-RotSpinMeters", "In real life a thrown knife completes 1 spin per ~2–3 m, but Cyberpunk's throw velocity is 3–4x faster (~35–55 m/s), which can make 2.0 m/rev look 'helicopter-fast' even in slow-mo. Recommended default 4.0 m gives smooth, weighty cinematic rotation without changing realistic impact rules (when the sync toggle below is OFF).");

        this.Text("TT-Opt-RotSpinRules", "Sync Blade/Handle Rules & Rangefinder to Spin Step");
        this.Text("TT-Desc-RotSpinRules", "OFF (default): spin step sliders change VISUAL rotation only — impact physics and the Rangefinder keep the realistic odd/even 1 m rhythm (1, 3, 5... = blade; 2, 4, 6... = handle). ON: both blade/handle hit physics AND Rangefinder hints dynamically match your custom meters-per-rotation setting!");

        this.Text("TT-Opt-RotKnifeSpeed", "Knife: Rotational Flight Speed (Multiplier)");
        this.Text("TT-Desc-RotKnifeSpeed", "Controls physical flight speed of Rotational knives (gravity is auto-compensated so max throw range stays identical!). Default: x1.0. Lower values (0.55–0.75) create a heavier, more realistic throw with clearer spin in slow-mo.");

        this.Text("TT-Opt-AxeSpinMeters", "Axe: Meters per Full Rotation");
        this.Text("TT-Desc-AxeSpinMeters", "Separate spin distance for Immersive Axe Throwing (also affects axe impact rules & Rangefinder when the sync toggle above is ON). Recommended default: 4.0 m.");

        this.Text("TT-Opt-AxeSpeed", "Axe: Flight Speed (Multiplier)");
        this.Text("TT-Desc-AxeSpeed", "Controls flight speed for Immersive Axes while preserving vanilla throw range via gravity compensation. Default: x1.0 (vanilla). Lower values (0.55–0.75) give tomahawks a weighty, readable spin.");

        // 7. No-Spin+
        this.Text("TT-Opt-NoSpinEnable", "Enable No-Spin+ Style");
        this.Text("TT-Desc-NoSpinEnable", "High-powered straight long-range throw that always lands blade-first, balanced by stamina cost and a longer passive return cooldown (Juggler & manual pickup stay instant).");

        this.Text("TT-Opt-NoSpinRange", "Throw Range Multiplier");
        this.Text("TT-Desc-NoSpinRange", "Recommended (Pro): x2.0. With auto-scaling: Novice x1.5, Phenom x2.2, Legend x2.5.");

        this.Text("TT-Opt-NoSpinSpeed", "No-Spin+: Knife Flight Speed (Multiplier)");
        this.Text("TT-Desc-NoSpinSpeed", "Controls physical flight speed of No-Spin+ knives (gravity is auto-compensated so max throw range stays identical!). Default: x1.0. Lower values (0.55–0.75) give a heavier, more cinematic throw.");

        this.Text("TT-Opt-NoSpinCdMult", "Return Cooldown Multiplier");
        this.Text("TT-Desc-NoSpinCdMult", "Passive recovery multiplier (Juggler & manual pickup are always instant). Recommended (Pro): x4.0 (Novice x5.5, Phenom x3.5, Legend x3.0).");

        this.Text("TT-Opt-NoSpinStamina", "Require & Consume Stamina on Throw");
        this.Text("TT-Desc-NoSpinStamina", "ON (default): No-Spin+ requires sufficient stamina and consumes the percentage below (50%) on throw. Below the threshold, throwing is blocked until stamina recovers. OFF: no stamina restriction.");

        this.Text("TT-Opt-NoSpinStaminaPct", "Stamina Cost & Min Threshold (%)");
        this.Text("TT-Desc-NoSpinStaminaPct", "Percentage of max stamina consumed per No-Spin+ throw and minimum stamina required to throw. Recommended: 50%.");
    }
}
