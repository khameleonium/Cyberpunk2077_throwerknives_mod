local settings = {
  shouldSilencedGunshotsBeStealthy = true,
  shouldThrownKnivesBeStealthy = true,
  silencedGunshotMinDistance = 2.0,
  thrownKnifeMinDistance = 2.0,
  autoDetectionHitCount = 3,
  baseDetectionChance = 0,
  perHitDetectionChance = 25,
  secondsToDetect = 0,
  afterStealthHitNoKillDebuff = true,
  afterStealthHitKillDebuff = false,
  debuffDuration = 5.0,
  debuffVisibilityModifier = 0.5,
  showDebuffIcon = true,
  -- soundStimulusRadius = 20.0,
  -- closestEnemySearch = false
  -- searchAccuracy = 0.5,
  -- dynamicAccuracy = false
}

function Deepcopy(orig)
  local orig_type = type(orig)
  local copy
  if orig_type == 'table' then
      copy = {}
      for orig_key, orig_value in next, orig, nil do
          copy[Deepcopy(orig_key)] = Deepcopy(orig_value)
      end
      setmetatable(copy, Deepcopy(getmetatable(orig)))
  else -- number, string, boolean, etc
      copy = orig
  end
  return copy
end

local defaults = Deepcopy(settings)

local GameUI = require('GameUI')
local GameSettings = require('GameSettings')
local lang = ""

registerForEvent("onInit", function()
  lang = NameToString(GameSettings.Get("/language/OnScreen"))
  
  SetupLanguageListener()
  LoadSettings()
  SetupMenu()

  SetTweakValues()

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "ShouldSilencedGunshotsBeStealthy;", function ()
    return settings.shouldSilencedGunshotsBeStealthy
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "ShouldThrownKnivesBeStealthy;", function ()
    return settings.shouldThrownKnivesBeStealthy
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "SilencedGunshotMinDistance;", function ()
    return settings.silencedGunshotMinDistance
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "ThrownKnifeMinDistance;", function ()
    return settings.thrownKnifeMinDistance
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "AutoDetectionHitCount;", function ()
    return settings.autoDetectionHitCount
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "BaseDetectionChance;", function ()
    return settings.baseDetectionChance
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "PerHitDetectionChance;", function ()
    return settings.perHitDetectionChance
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "SecondsToDetection;", function ()
    return settings.secondsToDetect
  end)

  -- Override("SilentSilencersAndKnives.SilentSilencersConfig", "SoundStimulusRadius;", function ()
  --   return settings.soundStimulusRadius
  -- end)

  -- Override("SilentSilencersAndKnives.SilentSilencersConfig", "ClosestEnemySearch;", function ()
  --   return settings.closestEnemySearch
  -- end)

  -- Override("SilentSilencersAndKnives.SilentSilencersConfig", "SearchAccuracy;", function ()
  --   return settings.searchAccuracy
  -- end)

  -- Override("SilentSilencersAndKnives.SilentSilencersConfig", "UseDynamicAccuracy;", function ()
  --   return settings.dynamicAccuracy
  -- end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "AfterStealthHitNoKillDebuff;", function ()
    return settings.afterStealthHitNoKillDebuff
  end)

  Override("SilentSilencersAndKnives.SilentSilencersConfig", "AfterStealthHitKillDebuff;", function ()
    return settings.afterStealthHitKillDebuff
  end)
end)

function SetupLanguageListener()
  GameUI.Listen("MenuNav", function(state)
		if state.lastSubmenu ~= nil and state.lastSubmenu == "Settings" then
      local newLang = NameToString(GameSettings.Get("/language/OnScreen"))
      if lang ~= newLang then
        lang = newLang
        SetupMenu()
      end
      SaveSettings()
      SetTweakValues()
    end
	end)
end

function LoadSettings()
  local file = io.open('settings.json', 'r')
  if file ~= nil then
    local contents = file:read("*a")
    local validJson, savedSettings = pcall(function() return json.decode(contents) end)
    file:close()

    if validJson then
      for key, _ in pairs(settings) do
        if savedSettings[key] ~= nil then
          settings[key] = savedSettings[key]
        end
      end
    end
  end
end

function SaveSettings()
  local validJson, contents = pcall(function() return json.encode(settings) end)

  if validJson and contents ~= nil then
    local file = io.open("settings.json", "w+")
    file:write(contents)
    file:close()
  end
end

function SetupMenu()
  local nativeSettings = GetMod("nativeSettings")

  if not nativeSettings.pathExists("/SilentSilencers") then
    nativeSettings.addTab("/SilentSilencers", "Тихие глушители и ножи")
  end

  if nativeSettings.pathExists("/SilentSilencers/basic") then
    nativeSettings.removeSubcategory("/SilentSilencers/basic")
  end
  nativeSettings.addSubcategory("/SilentSilencers/basic", "Основные настройки")

  -- Parameters: path, label, desc, currentValue, defaultValue, callback
  nativeSettings.addSwitch("/SilentSilencers/basic", "Выстрелы с глушителем не поднимают тревогу", "Выстрелы с глушителем с дистанции больше минимальной (ниже) не начинают открытый бой", settings.shouldSilencedGunshotsBeStealthy, defaults.shouldSilencedGunshotsBeStealthy, function(state)
    settings.shouldSilencedGunshotsBeStealthy = state
  end)

  -- Parameters: path, label, desc, min, max, step, format, currentValue, defaultValue, callback
  nativeSettings.addRangeFloat("/SilentSilencers/basic", "Мин. дистанция для глушителя (м)", "Ближе этого расстояния выстрелы с глушителем начнут бой (0 — никогда не начинают бой)", 0, 200, 1, "%.0f", settings.silencedGunshotMinDistance, defaults.silencedGunshotMinDistance, function(value)
    settings.silencedGunshotMinDistance = value
  end)

  nativeSettings.addSwitch("/SilentSilencers/basic", "Метательные ножи не поднимают тревогу", "Броски ножей с дистанции больше минимальной (ниже) не начинают открытый бой", settings.shouldThrownKnivesBeStealthy, defaults.shouldThrownKnivesBeStealthy, function(state)
    settings.shouldThrownKnivesBeStealthy = state
  end)

  nativeSettings.addRangeFloat("/SilentSilencers/basic", "Мин. дистанция для ножей (м)", "Ближе этого расстояния броски ножей начнут бой (0 — никогда не начинают бой)", 0, 200, 1, "%.0f", settings.thrownKnifeMinDistance, defaults.thrownKnifeMinDistance, function(value)
    settings.thrownKnifeMinDistance = value
  end)

  if nativeSettings.pathExists("/SilentSilencers/cover_debuff") then
    nativeSettings.removeSubcategory("/SilentSilencers/cover_debuff")
  end
  nativeSettings.addSubcategory("/SilentSilencers/cover_debuff", "Штраф скрытности после атаки")

  nativeSettings.addSwitch("/SilentSilencers/cover_debuff", "Штраф при несмертельном попадании", "Убирает бонус укрытия и повышает вашу заметность на короткое время после скрытной атаки.\n\nСрабатывает только при атаках, которые не убили цель (в обычной игре они сразу начинали бой).", settings.afterStealthHitNoKillDebuff, defaults.afterStealthHitNoKillDebuff, function(state)
    settings.afterStealthHitNoKillDebuff = state
  end)

  nativeSettings.addSwitch("/SilentSilencers/cover_debuff", "Штраф при смертельном попадании", "Убирает бонус укрытия и повышает вашу заметность на короткое время после скрытной атаки.\n\nСрабатывает только при смертельных скрытных атаках (в обычной игре они НЕ начинали бой).", settings.afterStealthHitKillDebuff, defaults.afterStealthHitKillDebuff, function(state)
    settings.afterStealthHitKillDebuff = state
  end)

  nativeSettings.addRangeFloat("/SilentSilencers/cover_debuff", "Длительность штрафа (сек)", "Длительность в секундах.\n\nТребуется перезагрузка сохранения.", 0, 30, 0.5, "%.1f", settings.debuffDuration, defaults.debuffDuration, function(value)
    settings.debuffDuration = value
  end)

  nativeSettings.addRangeFloat("/SilentSilencers/cover_debuff", "Повышение заметности", "Прибавка к заметности (для ориентира: укрытие обычно даёт -0.5 к заметности).\n\nТребуется перезагрузка сохранения.", 0, 1, 0.05, "%.2f", settings.debuffVisibilityModifier, defaults.debuffVisibilityModifier, function(value)
    settings.debuffVisibilityModifier = value
  end)

  nativeSettings.addSwitch("/SilentSilencers/cover_debuff", "Показывать иконку штрафа", "Если включено, при активном штрафе в строке статусов будет видна иконка и оставшееся время.\n\nТребуется перезагрузка сохранения.", settings.showDebuffIcon, defaults.showDebuffIcon, function(state)
    settings.showDebuffIcon = state
  end)

  -- if nativeSettings.pathExists("/SilentSilencers/sound_stimulus") then
  --   nativeSettings.removeSubcategory("/SilentSilencers/sound_stimulus")
  -- end
  -- nativeSettings.addSubcategory("/SilentSilencers/sound_stimulus", "Sound stimulus to nearby enemies")

  -- nativeSettings.addRangeFloat("/SilentSilencers/sound_stimulus", "Enemy sound stimulus range (m)", "Enemies in range of you and in the same squad as your target may search in your vicinity", 0, 200, 1, "%.0f", settings.soundStimulusRadius, defaults.soundStimulusRadius, function(value)
  --   settings.soundStimulusRadius = value
  -- end)

  -- nativeSettings.addSwitch("/SilentSilencers/silent_silencers", "Closest enemy search", "The closest enemy in the same squad will search in your location", settings.closestEnemySearch, defaults.closestEnemySearch, function(state)
  --   settings.closestEnemySearch = state
  -- end)

  -- nativeSettings.addRangeFloat("/SilentSilencers/silent_silencers", "Fixed enemy search accuracy", "Higher numbers make the enemy walk to a point closer to your last location", 0, 1, 0.5, "%.2f", settings.searchAccuracy, defaults.searchAccuracy, function(value)
  --   settings.searchAccuracy = value
  -- end)

  -- nativeSettings.addSwitch("/SilentSilencers/silent_silencers", "Dynamic search accuracy", "Search accuracy will increase with multiple attacks from same area, decrease over time and with movement", settings.dynamicAccuracy, defaults.dynamicAccuracy, function(state)
  --   settings.dynamicAccuracy = state
  -- end)

  if nativeSettings.pathExists("/SilentSilencers/auto_detection") then
    nativeSettings.removeSubcategory("/SilentSilencers/auto_detection")
  end
  nativeSettings.addSubcategory("/SilentSilencers/auto_detection", "Авто / случайное обнаружение")

  -- Parameters: path, label, desc, min, max, step, currentValue, defaultValue, callback, optionalIndex
  nativeSettings.addRangeInt("/SilentSilencers/auto_detection", "Попаданий до автообнаружения", "После этого числа атак враг гарантированно обнаружит вас (0 — выкл)", 0, 10, 1, settings.autoDetectionHitCount, defaults.autoDetectionHitCount, function(value)
    settings.autoDetectionHitCount = value
  end)

  nativeSettings.addRangeInt("/SilentSilencers/auto_detection", "Базовый шанс обнаружения (%)", "Начальный шанс быть обнаруженным (%)", 0, 100, 1, settings.baseDetectionChance, defaults.baseDetectionChance, function(value)
    settings.baseDetectionChance = value
  end)

  nativeSettings.addRangeInt("/SilentSilencers/auto_detection", "Шанс за каждое попадание (%)", "Дополнительный шанс обнаружения за каждое предыдущее попадание (%)", 0, 100, 1, settings.perHitDetectionChance, defaults.perHitDetectionChance, function(value)
    settings.perHitDetectionChance = value
  end)

  nativeSettings.addRangeInt("/SilentSilencers/auto_detection", "Секунд до обнаружения", "Враг обнаружит вас через указанное число секунд, если останется жив (0 — выкл)", 0, 60, 1, settings.secondsToDetect, defaults.secondsToDetect, function(value)
    settings.secondsToDetect = value
  end)

  nativeSettings.refresh()
end

function SetTweakValues()
  TweakDB:SetFlat("SilentSilencerDebuffDuration.value", settings.debuffDuration)
  TweakDB:SetFlat("SilentSilencerDebuffVisibilityStat.value", settings.debuffVisibilityModifier)

  if settings.showDebuffIcon then
    TweakDB:SetFlat("BaseStatusEffect.SilentSilencerDebuff.uiData", "SilentSilencerDebuffUIData")
  else
    TweakDB:SetFlat("BaseStatusEffect.SilentSilencerDebuff.uiData", "")
  end
end
