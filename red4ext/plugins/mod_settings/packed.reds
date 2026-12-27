// Mod Settings 0.2.39
// Copyright (c) 2026 Jack Humbert. All rights reserved.
// Licensed under the MIT license. See the license.md in the root project for details.
// https://github.com/jackhumbert/mod_settings

// This file was automatically generated on 2026-12-14 18:27:15 UTC

// mod_settings/Extensions/ActionName.reds

@addMethod(inkActionName)
public native func ToName() -> CName;

// mod_settings/Extensions/MenuItemListGameController.reds

// Adds the Mod Settings entry next to one of the game's own entries instead of
// replacing the menus' PopulateMenuItemList, so entries a patch adds survive and
// the indices the game hardcodes stay put (the 2.5 main menu attaches its mod.io
// tooltip to whatever item sits where its Mods entry should be).
@addField(gameuiMenuItemListGameController)
private let m_modSettingsAdded: Bool;

@wrapMethod(gameuiMenuItemListGameController)
protected func AddMenuItem(const label: script_ref<String>, spawnEvent: CName) {
  wrappedMethod(label, spawnEvent);
  // Main and pause menus: right after the game's Mods entry. The death menu has none.
  if Equals(spawnEvent, n"OnSwitchToModioMenu")
      || (Equals(spawnEvent, n"OnSwitchToSettings") && this.IsA(n"DeathMenuGameController")) {
    wrappedMethod(GetLocalizedText("UI-Labels-ModSettings"), n"OnSwitchToModSettings");
    this.m_modSettingsAdded = true;
  };
}

// Fallback for when the Mods entry never shows up (another mod hides the mod.io
// entry or replaces PopulateMenuItemList without it): append at the end.
@addMethod(gameuiMenuItemListGameController)
protected func AddModSettingsIfMissing() {
  if !this.m_modSettingsAdded {
    this.AddMenuItem(GetLocalizedText("UI-Labels-ModSettings"), n"OnSwitchToModSettings");
    this.m_modSettingsAdded = true;
    this.m_menuListController.Refresh();
  };
}

@wrapMethod(PauseMenuGameController)
private func PopulateMenuItemList() {
  this.m_modSettingsAdded = false;
  wrappedMethod();
  this.AddModSettingsIfMissing();
}

@wrapMethod(SingleplayerMenuGameController)
private func PopulateMenuItemList() {
  this.m_modSettingsAdded = false;
  wrappedMethod();
  this.AddModSettingsIfMissing();
}


// mod_settings/Extensions/MenuScenario_DeathMenu.reds

@addMethod(MenuScenario_DeathMenu)
protected cb func OnSwitchToModSettings() -> Bool {
    this.SwitchMenu(n"mod_settings_main");
}


// mod_settings/Extensions/MenuScenario_PauseMenu.reds

@addMethod(MenuScenario_PauseMenu)
protected cb func OnSwitchToModSettings() -> Bool {
    this.SwitchMenu(n"mod_settings_main");
}

// The game hands Back to settings_main only and closes every other page itself, so Back in Mod Settings closed
// the page without saving or dropping its unapplied changes. The page takes Back, saves, and closes itself
// (OnCloseSettingsScreen); when nothing takes it (the page never came up), the game's Back goes on as before.
@wrapMethod(MenuScenario_PauseMenu)
protected cb func OnBack() -> Bool {
    if Equals(this.m_currMenuName, n"mod_settings_main") && Equals(this.m_prevMenuName, n"None") {
        if this.GetMenusState().DispatchEvent(n"mod_settings_main", n"OnBack") {
            return true;
        }
    }
    return wrappedMethod();
}

// the page asks to close once it has saved (RequestClose); back to the pause menu, as the game's settings do
@addMethod(MenuScenario_PauseMenu)
protected cb func OnCloseModSettingsScreen() -> Bool {
    this.OnCloseSettingsScreen();
}


// mod_settings/Extensions/MenuScenario_SingleplayerMenu.reds

@addMethod(MenuScenario_SingleplayerMenu)
protected cb func OnSwitchToModSettings() -> Bool {
    this.CloseSubMenu();
    this.SwitchToScenario(n"MenuScenario_ModSettings");
}

@addMethod(MenuScenario_SingleplayerMenu)
protected cb func OnCloseModSettings() -> Bool {
    if Equals(this.m_currSubMenuName, n"mod_settings_main") {
        this.CloseSubMenu();
    };
}


// mod_settings/Extensions/SettingsCategoryController.reds

@wrapMethod(SettingsCategoryController)
public final func Setup(label: CName) -> Void {
  if ModSettings.GetInstance().isActive {
    let labelString: String = GetLocalizedTextByKey(label);
    if StrLen(labelString) == 0 {
        labelString = ToString(label);
    };
    inkTextRef.SetText(this.m_label, labelString);
  } else {
    wrappedMethod(label);
  }
}

// mod_settings/Extensions/SettingsSelectorControllers.reds

// @wrapMethod(SettingsSelectorControllerBool)
// private func AcceptValue(forward: Bool) -> Void {
//     let ns = NativeSettings.GetInstance();
//     if ns.fromMods {
//         let ot = ns.GetOptionTable(this) as ConfigVarBool;
//         inkWidgetRef.SetVisible(this.m_onState, ot.GetValue());
//         inkWidgetRef.SetVisible(this.m_offState, !ot.GetValue());
//         // data.callback(data.state)
//     }
//     wrappedMethod(forward);
// }

// @wrapMethod(SettingsSelectorControllerInt)
// public func Refresh() -> Void {
//     let ns = NativeSettings.GetInstance();
//     if ns.fromMods {
//         let ot = ns.GetOptionTable(this) as ConfigVarInt;
//         if ot.GetValue() != this.m_newValue {
//             ot.SetValue(this.m_newValue);
//             inkTextRef.SetText(this.m_ValueText, ToString(this.m_newValue));
//             this.m_sliderController.ChangeValue(Cast<Float>(this.m_newValue));
//         }
//     } else {
//         wrappedMethod();
//     }
// }

// @wrapMethod(SettingsSelectorControllerInt)
// public func ChangeValue(forward: Bool) -> Void {
//     let ns = NativeSettings.GetInstance();
//     if ns.fromMods {
//         let ot = ns.GetOptionTable(this) as ConfigVarInt;
//         let step: Int32 = forward ? ot.GetStepValue() : -ot.GetStepValue();
//         this.m_newValue = Clamp(this.m_newValue + step, ot.GetMinValue(), ot.GetMaxValue());
//         this.Refresh();
//     } else {
//         wrappedMethod(forward);
//     }
// }

// @addMethod(SettingsSelectorController)
// public func SetupMod(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
//   this.m_SettingsEntry = entry;
//   this.m_IsPreGame = isPreGame;
//   this.m_varGroupPath = this.m_SettingsEntry.GetGroupPath();
//   this.m_varName = this.m_SettingsEntry.GetName();
//   this.BindSettings(entry);
// }

@wrapMethod(SettingsSelectorController)
public func Refresh() -> Void {
  if ModSettings.GetInstance().isActive {
    let i: Int32;
    let languageProvider: ref<inkLanguageOverrideProvider>;
    let modifiedSymbol: String;
    let text: String;
    let updatePolicy: ConfigVarUpdatePolicy;
    let wasModified: Bool;
    let size: Int32 = this.m_SettingsEntry.GetDisplayNameKeysSize();
    if size > 0 {
      text = NameToString(this.m_SettingsEntry.GetDisplayName());
      i = 0;
      while i < size {
        text = StrReplace(text, "%", GetLocalizedTextByKey(this.m_SettingsEntry.GetDisplayNameKey(i)));
        i += 1;
      };
    } else {
      text = GetLocalizedTextByKey(this.m_SettingsEntry.GetDisplayName());
    };
    updatePolicy = this.m_SettingsEntry.GetUpdatePolicy();
    if Equals(text, "") {
      text = NameToString(this.m_SettingsEntry.GetDisplayName());
    };
    if Equals(updatePolicy, ConfigVarUpdatePolicy.ConfirmationRequired) {
      modifiedSymbol = "*";
      wasModified = this.m_SettingsEntry.HasRequestedValue();
    } else {
      if Equals(updatePolicy, ConfigVarUpdatePolicy.RestartRequired) || Equals(updatePolicy, ConfigVarUpdatePolicy.LoadLastCheckpointRequired) {
        modifiedSymbol = "!";
        wasModified = this.m_SettingsEntry.HasRequestedValue() || this.m_SettingsEntry.WasModifiedSinceLastSave();
      } else {
        modifiedSymbol = "";
        wasModified = false;
      };
    };
    languageProvider = inkWidgetRef.GetUserData(this.m_LabelText, n"inkLanguageOverrideProvider") as inkLanguageOverrideProvider;
    languageProvider.SetLanguage(scnDialogLineLanguage.Origin);
    inkTextRef.UpdateLanguageResources(this.m_LabelText, false);
    inkTextRef.SetText(this.m_LabelText, text);
    inkWidgetRef.SetVisible(this.m_ModifiedFlag, wasModified);
    inkTextRef.SetText(this.m_ModifiedFlag, modifiedSymbol);
  } else {
    wrappedMethod();
  }
}

// @wrapMethod(SettingsSelectorControllerBool)
// private func AcceptValue(forward: Bool) -> Void {
//   wrappedMethod(forward);
//   this.Refresh();
// }

@wrapMethod(SettingsSelectorController)
protected cb func OnLeft(e: ref<inkPointerEvent>) -> Bool {
  let og = wrappedMethod(e);
  if ModSettings.GetInstance().isActive {
    this.Refresh();
  }
  return og;
}

@wrapMethod(SettingsSelectorController)
protected cb func OnRight(e: ref<inkPointerEvent>) -> Bool {
  let og = wrappedMethod(e);
  if ModSettings.GetInstance().isActive {
    this.Refresh();
  }
  return og;
}

// @wrapMethod(SettingsSelectorControllerListName)
// public func Refresh() -> Void {
//   if ModSettings.GetInstance().isActive {
//     let params: ref<inkTextParams>;
//     super.Refresh();
//     this.UpdateValueTextLanguageResources();
//     if !this.m_realValue.ListHasDisplayValues() {
//       inkTextRef.SetText(this.m_ValueText, ToString(this.m_realValue.GetValueFor(this.m_currentIndex)));
//     } else {
//       if Equals(this.m_additionalText, n"") {
//         inkTextRef.SetText(this.m_ValueText, ToString(this.m_realValue.GetDisplayValue(this.m_currentIndex)));
//       } else {
//         params = new inkTextParams();
//         // params.AddLocalizedString("description", GetLocalizedTextByKey(this.m_realValue.GetDisplayValue(this.m_currentIndex)));
//         params.AddString("description", ToString(this.m_realValue.GetDisplayValue(this.m_currentIndex)));
//         params.AddLocalizedString("additional_text", ToString(this.m_additionalText));
//         inkTextRef.SetLocalizedTextScript(this.m_ValueText, "LocKey#76949", params);
//       };
//     };
//     this.SelectDot(this.m_currentIndex);
//   } else {
//     wrappedMethod();
//   }
// }


// mod_settings/MenuScenario_ModSettings.reds

public class MenuScenario_ModSettings extends MenuScenario_PreGameSubMenu {

  protected cb func OnEnterScenario(prevScenario: CName, userData: ref<IScriptable>) -> Bool {
    super.OnEnterScenario(prevScenario, userData);
    this.GetMenusState().OpenMenu(n"mod_settings_main", userData);
  }

  protected cb func OnLeaveScenario(nextScenario: CName) -> Bool {
    super.OnLeaveScenario(nextScenario);
    this.GetMenusState().CloseMenu(n"mod_settings_main");
  }

  protected func OnSubmenuOpen() -> Void {
    this.GetMenusState().CloseMenu(n"mod_settings_main");
  }

  protected cb func OnSettingsBack() -> Bool {
    if NotEquals(this.m_currSubMenuName, n"") {
      this.CloseSubMenu();
      this.GetMenusState().OpenMenu(n"mod_settings_main");
    } else {
      this.CloseSettings(false);
    };
  }

  protected cb func OnCloseModSettingsScreen() -> Bool {
    this.CloseSettings(true);
  }

  private final func CloseSettings(forceCloseSettings: Bool) -> Void {
    let menuState: wref<inkMenusState> = this.GetMenusState();
    if forceCloseSettings {
      menuState.CloseMenu(n"mod_settings_main");
      if NotEquals(this.m_currSubMenuName, n"") {
        if !menuState.DispatchEvent(this.m_currSubMenuName, n"OnBack") {
          this.CloseSubMenu();
        };
      } else {
        this.SwitchToScenario(this.m_prevScenario);
      };
    } else {
      // Nothing takes the event when the page never came up (missing or
      // overridden menu resources); close anyway so Back never strands the
      // player on a blank screen.
      if !menuState.DispatchEvent(n"mod_settings_main", n"OnBack") {
        this.CloseSettings(true);
      };
    };
  }

  protected cb func OnMainMenuBack() -> Bool {
    this.SwitchToScenario(this.m_prevScenario);
  }
}

// mod_settings/ModSettings.reds

public native class ModSettings extends IScriptable {
    public native static func GetInstance() -> ref<ModSettings>;
    public native static func GetMods() -> array<CName>;
    public native static func GetCategories(mod: CName) -> array<CName>;
    public native static func GetVars(mod: CName, category: CName) -> array<ref<ConfigVar>>;
    public native static func AcceptChanges() -> Void;
    public native static func RejectChanges() -> Void;
    public native static func RestoreDefaults(mod: CName) -> Void;

    // update class variables when changes are made
    public native static func RegisterListenerToClass(self: ref<IScriptable>) -> Void;
    public native static func UnregisterListenerToClass(self: ref<IScriptable>) -> Void;

    // listen for events through callbacks
    // OnModVariableChangeRequested(groupPath: CName, varName: CName)
    // OnModVariableChangeAccepted(groupPath: CName, varName: CName)
    // OnModSettingsChange()
    public native static func RegisterListenerToModifications(self: ref<IScriptable>) -> Void;
    public native static func UnregisterListenerToModifications(self: ref<IScriptable>) -> Void;

    public native let changesRequested: Bool;
    
    public let isActive: Bool;
}

public native class ModConfigVarBool extends ConfigVar {
  public native func SetValue(value: Bool) -> Void;
  public native func GetValue() -> Bool;
  public native func GetDefaultValue() -> Bool;
  public func Toggle() -> Void {
    this.SetValue(!this.GetValue());
  }
}

public native class ModConfigVarName extends ConfigVar {
  public native func SetValue(value: CName) -> Void;
  public native func GetValue() -> CName;
  public native func GetDefaultValue() -> CName;
}

// A String setting: free text, at most GetMaxLength characters (ModSettings.maxLength, 256 when unset, at most 1000;
// SetValue cuts a longer text). Its row is ModStngsTextRowController's.
public native class ModConfigVarString extends ConfigVar {
  public native func SetValue(value: String) -> Void;
  public native func GetValue() -> String;
  public native func GetDefaultValue() -> String;
  public native func GetMaxLength() -> Uint32;
}

public native class ModConfigVarKeyBinding extends ConfigVar {
  public native func SetValue(value: EInputKey) -> Void;
  public native func GetValue() -> EInputKey;
  public native func GetDefaultValue() -> EInputKey;

  public func SetValueName(value: CName) -> Void {
    this.SetValue(IntEnum<EInputKey>(EnumValueFromName(n"EInputKey", value)));
  } 

  public func GetValueName() -> CName {
    return EnumValueToName(n"EInputKey", Cast<Int64>(EnumInt(this.GetValue())));
  } 

  public func GetDefaultValueName() -> CName {
    return EnumValueToName(n"EInputKey", Cast<Int64>(EnumInt(this.GetDefaultValue())));
  } 
}

public native class ModConfigVarFloat extends ConfigVar {
  public native func SetValue(value: Float) -> Void;
  public native func GetValue() -> Float;
  public native func GetDefaultValue() -> Float;
  public native func GetMinValue() -> Float;
  public native func GetMaxValue() -> Float;
  public native func GetStepValue() -> Float;
}

public native class ModConfigVarInt32 extends ConfigVar {
  public native func SetValue(value: Int32) -> Void;
  public native func GetValue() -> Int32;
  public native func GetDefaultValue() -> Int32;
  public native func GetMinValue() -> Int32;
  public native func GetMaxValue() -> Int32;
  public native func GetStepValue() -> Int32;
}

public native class ModConfigVarEnum extends ConfigVar {
  public native func GetValueFor(index: Int32) -> Int32;
  public native func GetValue() -> Int32;
  public native func GetDefaultValue() -> Int32;
  public native func GetValues() -> array<Int32>;
  public native func GetIndexFor(value: Int32) -> Int32;
  public native func GetIndex() -> Int32;
  public native func GetDefaultIndex() -> Int32;
  public native func SetIndex(index: Int32) -> Void;
  public native func GetDisplayValue(index: Int32) -> CName;
}

// public class ModSettingsTest {

// @runtimeProperty("ModSettings.mod", "Test mod")
// public let vehicleFlight: EInputKey = EInputKey.IK_L;

// @runtimeProperty("ModSettings.mod", "Test mod")
// public let not_found: EInputKey = EInputKey.IK_A;

// @runtimeProperty("ModSettings.mod", "Stone Mod")
// public let stoneValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Introduce Mod")
// public let introduceValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Gaudy Mod")
// public let gaudyValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Violent Mod")
// public let violentValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Farm Mod")
// public let farmValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Loutish Mod")
// public let loutishValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Toothsome Mod")
// public let toothsomeValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Check Mod")
// public let checkValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Lavish Mod")
// public let lavishValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Weary Mod")
// public let wearyValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Permit Mod")
// public let permitValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Division Mod")
// public let divisionValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Cake Mod")
// public let cakeValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Possess Mod")
// public let possessValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Pump Mod")
// public let pumpValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Stage Mod")
// public let stageValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Tub Mod")
// public let tubValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Love Mod")
// public let loveValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Known Mod")
// public let knownValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Far Mod")
// public let farValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Bell Mod")
// public let bellValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Waggish Mod")
// public let waggishValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Honorable Mod")
// public let honorableValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Vivacious Mod")
// public let vivaciousValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Offend Mod")
// public let offendValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Call Mod")
// public let callValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Good Mod")
// public let goodValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Tremendous Mod")
// public let tremendousValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Cycle Mod")
// public let cycleValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Provide Mod")
// public let provideValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Price Mod")
// public let priceValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Purpose Mod")
// public let purposeValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Cellar Mod")
// public let cellarValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Icky Mod")
// public let ickyValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Hobbies Mod")
// public let hobbiesValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Sweater Mod")
// public let sweaterValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Detect Mod")
// public let detectValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Knot Mod")
// public let knotValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Visit Mod")
// public let visitValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Double Mod")
// public let doubleValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Please Mod")
// public let pleaseValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Can Mod")
// public let canValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Classy Mod")
// public let classyValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Grieving Mod")
// public let grievingValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Gullible Mod")
// public let gullibleValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Inexpensive Mod")
// public let inexpensiveValue: Float = 0.0;

// @runtimeProperty("ModSettings.mod", "Reflect Mod")
// public let reflectValue: Float = 0.0;

// }

// mod_settings/ModSettingsMainGameController.reds

// queued by OnModVariableChangeRequested: the rows a mod lists may have changed (ModSettings.dependency)
public class ModStngsRowsChangedEvent extends Event {}

// queued while a page or the search results still have rows to spawn: the next batch, a frame later. A page shown
// since then has its own generation, and the old page's events do nothing.
public class ModStngsSpawnRowsEvent extends Event {
  public let generation: Int32;
}

public class ModStngsMainGameController extends gameuiSettingsMenuGameController {

  private let m_scrollPanel: inkWidgetRef;
  private let m_selectorWidget: inkWidgetRef;
  private let m_buttonHintsManagerRef: inkWidgetRef;
  private let m_settingsOptionsList: inkCompoundRef;
  private let m_applyButton: inkWidgetRef;
  private let m_resetButton: inkWidgetRef;
  private let m_defaultButton: inkWidgetRef;
  private let m_brightnessButton: inkWidgetRef;
  private let m_hdrButton: inkWidgetRef;
  private let m_controllerButton: inkWidgetRef;
  private let m_benchmarkButton: inkWidgetRef;
  private let m_descriptionText: inkTextRef;
  private let m_previousButtonHint: inkWidgetRef;
  private let m_nextButtonHint: inkWidgetRef;
  private let m_languageInstallProgressBarRoot: inkWidgetRef;
  
  private let m_languageInstallProgressBar: wref<SettingsLanguageInstallProgressBar>;
  private let m_menuEventDispatcher: wref<inkMenuEventDispatcher>;
  private let m_settingsElements: array<wref<SettingsSelectorController>>;
  private let m_buttonHintsController: wref<ButtonHints>;
  private let m_data: array<SettingsCategory>;
  private let m_menusList: array<CName>;
  private let m_eventsList: array<CName>;
  // private let m_settingsListener: ref<ModSettingsVarListener>;
  // private let m_settingsNotificationListener: ref<ModSettingsNotificationListener>;
  private let m_settings: ref<UserSettings>;
  private let m_isPreGame: Bool;
  private let m_benchmarkNotificationToken: ref<inkGameNotificationToken>;
  private let m_isKeybindingAlertEnabled: Bool;
  private let m_applyButtonEnabled: Bool;
  private let m_resetButtonEnabled: Bool;
  private let m_closeSettingsRequest: Bool;
  private let m_resetSettingsRequest: Bool;
  private let m_isDlcSettings: Bool;
  private let m_selectorCtrl: wref<ListController>;
  private let m_confirmationToken: ref<inkGameNotificationToken>;
  private let m_pendingDefaultsMod: CName;

  // the search bar above the mod list, copied from 2.5's mod.io browser (modio_browser_menu.inkwidget)
  // (found by path: the page's widget binds only the fields of the game's own settings controller)
  private let m_searchBar: wref<inkWidget>;
  private let m_searchInput: wref<inkTextInput>;
  private let m_searchPlaceholder: wref<inkText>;
  private let m_searchFocused: Bool;
  // the click that focused the bar also reaches OnButtonRelease, which would unfocus it again
  private let m_ignoreNextUnfocus: Bool;
  // the String setting's row being typed into (ModStngsTextRowController), if any: like the search bar, its keys are
  // not the page's shortcuts, Back ends it before closing the page, and a click elsewhere ends it
  private let m_textRow: wref<ModStngsTextRowController>;
  // the click that began typing also reaches OnButtonRelease
  private let m_ignoreNextTextUnfocus: Bool;
  // the lowercased words of the search, all of which a setting must match; empty when not searching
  private let m_searchTerms: array<String>;
  // whether each setting in m_data, in order, matches the search text (group path and name alongside): reading the
  // localized text of every setting again on each value change cost 25 ms with 2,400 settings
  private let m_matchGroups: array<CName>;
  private let m_matchNames: array<CName>;
  private let m_matchFlags: array<Bool>;
  private let m_matchWalk: Int32;
  private let m_nextGroups: array<CName>;
  private let m_nextNames: array<CName>;
  private let m_nextFlags: array<Bool>;

  // the rows still to spawn, in order: a header (m_pendingHeaders) where the option is null. A row costs about
  // 0.3 ms to spawn, so a long page spawns over several frames instead of stopping one
  private let m_pendingHeaders: array<CName>;
  private let m_pendingOptions: array<ref<ConfigVar>>;
  private let m_pendingNext: Int32;
  private let m_spawnGeneration: Int32;
  // the previous page's rows, first in the list: hidden at once and removed over the next frames, as removing 240
  // rows at once took about 40 ms
  private let m_staleRows: Int32;

  protected cb func OnInitialize() -> Void {
    ModSettings.GetInstance().isActive = true;
    inkWidgetRef.SetVisible(this.m_hdrButton, false);
    inkWidgetRef.SetVisible(this.m_controllerButton, false);
    inkWidgetRef.SetVisible(this.m_brightnessButton, false);
    inkWidgetRef.SetVisible(this.m_benchmarkButton, false);

    this.m_settings = this.GetSystemRequestsHandler().GetUserSettings();
    this.m_isPreGame = this.GetSystemRequestsHandler().IsPreGame();
    // this.m_settingsListener = new ModSettingsVarListener();
    // this.m_settingsListener.RegisterController(this);
    // this.m_settingsNotificationListener = new ModSettingsNotificationListener();
    // this.m_settingsNotificationListener.RegisterController(this);
    // this.m_settingsNotificationListener.Register();
    // this.m_languageInstallProgressBar = inkWidgetRef.GetControllerByType(this.m_languageInstallProgressBarRoot, n"SettingsLanguageInstallProgressBar") as SettingsLanguageInstallProgressBar;
    this.RegisterToGlobalInputCallback(n"OnPostOnRelease", this, n"OnButtonRelease");
    inkWidgetRef.GetControllerByType(this.m_applyButton, n"inkButtonController").RegisterToCallback(n"OnButtonClick", this, n"OnApplyButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_resetButton, n"inkButtonController").RegisterToCallback(n"OnButtonClick", this, n"OnResetButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_controllerButton, n"inkButtonController").RegisterToCallback(n"OnButtonClick", this, n"OnControllerButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_defaultButton, n"inkButtonController").RegisterToCallback(n"OnButtonClick", this, n"OnDefaultButtonReleased");
    this.m_selectorCtrl = inkWidgetRef.GetController(this.m_selectorWidget) as ListController;
    this.m_selectorCtrl.RegisterToCallback(n"OnItemActivated", this, n"OnMenuChanged");
    this.m_buttonHintsController = this.SpawnFromExternal(inkWidgetRef.Get(this.m_buttonHintsManagerRef), r"base\\gameplay\\gui\\common\\buttonhints.inkwidget", n"Root").GetController() as ButtonHints;
    this.FindSearchWidgets();
    this.m_searchPlaceholder.SetText(GetLocalizedText("UI-Modio-FiltersSorting-Search"));
    this.m_searchInput.SetMaxChars(40u);
    this.m_searchInput.RegisterToCallback(n"OnTextChanged", this, n"OnSearchTextChanged");
    this.m_searchBar.RegisterToCallback(n"OnRelease", this, n"OnSearchBarRelease");
    this.PopulateHints();
    this.PopulateSettingsData();
    // this.PopulateCategories(this.m_settings.GetMenuIndex());
    this.PopulateCategories(0);
    this.CheckButtons();
    this.PlayLibraryAnimation(n"intro");
    this.m_closeSettingsRequest = false;
    this.m_resetSettingsRequest = false;

    ModSettings.RegisterListenerToModifications(this);

    //super.OnInitialize();
  }

  public func OnModSettingsChange() -> Void {
    this.CheckButtons();
    this.PopulateSettingsData();
    this.PopulateCategorySettingsOptions(-1);
    this.RefreshInputIcons();
  }

  protected cb func OnSetUserData(userData: ref<IScriptable>) -> Bool {
    let settingsUserData: ref<SettingsMenuUserData> = userData as SettingsMenuUserData;
    if IsDefined(settingsUserData) {
      this.m_isDlcSettings = settingsUserData.m_isDlcSettings;
    };
  }

  protected cb func OnUninitialize() -> Bool {
    ModSettings.GetInstance().isActive = false;
    this.UnregisterFromGlobalInputCallback(n"OnPostOnRelease", this, n"OnButtonRelease");
    this.m_menuEventDispatcher.UnregisterFromEvent(n"OnBack", this, n"OnBack");
    this.m_selectorCtrl.UnregisterFromCallback(n"OnItemActivated", this, n"OnMenuChanged");
    inkWidgetRef.GetControllerByType(this.m_applyButton, n"inkButtonController").UnregisterFromCallback(n"OnButtonClick", this, n"OnApplyButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_resetButton, n"inkButtonController").UnregisterFromCallback(n"OnButtonClick", this, n"OnResetButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_controllerButton, n"inkButtonController").UnregisterFromCallback(n"OnButtonClick", this, n"OnControllerButtonReleased");
    inkWidgetRef.GetControllerByType(this.m_defaultButton, n"inkButtonController").UnregisterFromCallback(n"OnButtonClick", this, n"OnDefaultButtonReleased");
    this.m_searchInput.UnregisterFromCallback(n"OnTextChanged", this, n"OnSearchTextChanged");
    this.m_searchBar.UnregisterFromCallback(n"OnRelease", this, n"OnSearchBarRelease");

    ModSettings.UnregisterListenerToModifications(this);
    this.m_confirmationToken = null;

    //super.OnUninitialize();
  }

  public final func EnableApplyButton() -> Void {
    inkWidgetRef.SetVisible(this.m_applyButton, true);
    this.m_applyButtonEnabled = true;
  }

  public final func DisableApplyButton() -> Void {
    this.m_applyButtonEnabled = false;
    inkWidgetRef.SetVisible(this.m_applyButton, false);
  }

  public final func IsApplyButtonEnabled() -> Bool {
    return this.m_applyButtonEnabled;
  }

  public final func EnableResetButton() -> Void {
    this.m_resetButtonEnabled = true;
    inkWidgetRef.SetVisible(this.m_resetButton, true);
  }

  public final func DisableResetButton() -> Void {
    this.m_resetButtonEnabled = false;
    inkWidgetRef.SetVisible(this.m_resetButton, false);
  }

  public final func IsResetButtonEnabled() -> Bool {
    return this.m_resetButtonEnabled;
  }

  public final func CheckButtons() -> Void {
    // if !this.m_isDlcSettings && (this.m_settings.NeedsConfirmation() || this.m_settings.NeedsRestartToApply() || this.m_settings.NeedsLoadLastCheckpoint()) {
    let ms = ModSettings.GetInstance();
    if ms.changesRequested {
      this.EnableApplyButton();
      this.EnableResetButton();
    } else {
      this.DisableApplyButton();
      this.DisableResetButton();
    }
  }

  public func OnModVariableChangeRequested(groupPath: CName, varName: CName) -> Void {
    let i: Int32;
    let item: ref<SettingsSelectorController>;
    let size: Int32;
    // LogChannel(n"DEBUG", "[VAR] modified groupPath: " + NameToString(groupPath) + " varName: " + NameToString(varName));
    size = ArraySize(this.m_settingsElements);
    this.CheckButtons();
    i = 0;
    while i < size {
      item = this.m_settingsElements[i];
      if Equals(item.GetGroupPath(), groupPath) && Equals(item.GetVarName(), varName) {
        item.Refresh();
      };
      i += 1;
    };
    // the change can show or hide rows that depend on it; rebuilt a frame later, not under the row's own callback
    this.QueueEvent(new ModStngsRowsChangedEvent());
  }

  protected cb func OnRowsChanged(evt: ref<ModStngsRowsChangedEvent>) -> Bool {
    let idx = this.m_selectorCtrl.GetToggledIndex();
    if !this.IsSearching() && (idx < 0 || idx >= ArraySize(this.m_data)) {
      return false;
    }
    // the variables are read again (a hidden dependent is left out of GetVars); the rows are rebuilt only when
    // one showed or hid. While searching, settings matched before keep their match: no localized text is read
    let shown = this.ShownKeys(idx);
    this.PopulateSettingsData();
    if this.IsSearching() {
      this.ComputeSearchMatches();
    }
    if !ModStngsMainGameController.SameNames(this.ShownKeys(idx), shown) {
      this.PopulateCategorySettingsOptions(this.IsSearching() ? -1 : idx);
    }
  }

  // the rows the page lists, group path and name in turn: mod page idx's, or the search's
  private final func ShownKeys(idx: Int32) -> array<CName> {
    let out: array<CName>;
    if this.IsSearching() {
      if ArraySize(this.m_matchNames) != ModStngsMainGameController.VarCount(this.m_data) {
        this.ComputeSearchMatches();
      }
      let k = 0;
      for mod in this.m_data {
        for v in mod.options {
          if this.m_matchFlags[k] && IsDefined(v) && v.IsVisible() {
            ArrayPush(out, v.GetGroupPath());
            ArrayPush(out, v.GetName());
          }
          k += 1;
        }
        for sub in mod.subcategories {
          for v in sub.options {
            if this.m_matchFlags[k] && IsDefined(v) && v.IsVisible() {
              ArrayPush(out, v.GetGroupPath());
              ArrayPush(out, v.GetName());
            }
            k += 1;
          }
        }
      }
      return out;
    }
    if idx < 0 || idx >= ArraySize(this.m_data) {
      return out;
    }
    let category = this.m_data[idx];
    for v in category.options {
      if IsDefined(v) && v.IsVisible() {
        ArrayPush(out, v.GetGroupPath());
        ArrayPush(out, v.GetName());
      }
    }
    for sub in category.subcategories {
      for v in sub.options {
        if IsDefined(v) && v.IsVisible() {
          ArrayPush(out, v.GetGroupPath());
          ArrayPush(out, v.GetName());
        }
      }
    }
    return out;
  }

  private static func SameNames(a: array<CName>, b: array<CName>) -> Bool {
    if ArraySize(a) != ArraySize(b) {
      return false;
    }
    let i = 0;
    while i < ArraySize(a) {
      if NotEquals(a[i], b[i]) {
        return false;
      }
      i += 1;
    }
    return true;
  }

  private static func VarCount(data: array<SettingsCategory>) -> Int32 {
    let count = 0;
    for mod in data {
      count += ArraySize(mod.options);
      for sub in mod.subcategories {
        count += ArraySize(sub.options);
      }
    }
    return count;
  }

  // public final func WarnAboutEmptyKeyBindingValue() -> Void {
  //   if this.m_isKeybindingAlertEnabled && this.IsAnyActionWithoutAssignedKey() {
  //     this.PushNotification();
  //     this.m_isKeybindingAlertEnabled = false;
  //   };
  // }

  public final func OnSettingsNotify(status: ConfigNotificationType) -> Void {
    // this.WarnAboutEmptyKeyBindingValue();
    switch status {
      case ConfigNotificationType.RestartRequiredConfirmed:
      case ConfigNotificationType.ChangesApplied:
      case ConfigNotificationType.Saved:
        this.CheckSettings();
        this.PopulateSettingsData();
        this.PopulateCategorySettingsOptions(-1);
        this.RefreshInputIcons();
        break;
      case ConfigNotificationType.ChangesLoadLastCheckpointApplied:
        this.CheckSettings();
        this.PopulateSettingsData();
        this.PopulateCategorySettingsOptions(-1);
        GameInstance.GetTelemetrySystem(this.GetPlayerControlledObject().GetGame()).LogLastCheckpointLoaded();
        this.GetSystemRequestsHandler().LoadLastCheckpoint(true);
        this.RefreshInputIcons();
        break;
      case ConfigNotificationType.ChangesLoadLastCheckpointRejected:
      case ConfigNotificationType.RestartRequiredRejected:
      case ConfigNotificationType.ChangesRejected:
        this.m_closeSettingsRequest = false;
        this.CheckSettings();
        this.PopulateSettingsData();
        this.PopulateCategorySettingsOptions(-1);
        this.RefreshInputIcons();
        break;
      case ConfigNotificationType.ErrorSaving:
        this.RequestClose();
        break;
      case ConfigNotificationType.Refresh:
        this.PopulateSettingsData();
        this.PopulateCategorySettingsOptions(-1);
        this.RefreshInputIcons();
    };
  }

  protected func SetLanguagePackageInstallProgress(progress: Float) -> Void {
    this.m_languageInstallProgressBar.SetProgress(progress);
  }

  protected func SetLanguagePackageInstallProgressBar(progress: Float, completed: Bool, started: Bool) -> Void {
    this.m_languageInstallProgressBar.SetProgressBarVisiblity(!completed && started);
    this.m_languageInstallProgressBar.SetProgress(progress);
  }

  // private final func AddSettingsGroup(settingsGroup: ref<ConfigGroup>) -> Void {
  //   let category: SettingsCategory;
  //   let currentSettingsGroup: ref<ConfigGroup>;
  //   let currentSubcategory: SettingsCategory;
  //   let i: Int32;
  //   let settingsGroups: array<ref<ConfigGroup>>;
  //   category.label = settingsGroup.GetDisplayName();
  //   category.groupPath = settingsGroup.GetPath();
  //   if settingsGroup.HasVars(this.m_isPreGame) {
  //     category.options = settingsGroup.GetVars(this.m_isPreGame);
  //     category.isEmpty = false;
  //   };
  //   settingsGroups = settingsGroup.GetGroups(this.m_isPreGame);
  //   i = 0;
  //   while i < ArraySize(settingsGroups) {
  //     currentSettingsGroup = settingsGroups[i];
  //     if currentSettingsGroup.IsEmpty(this.m_isPreGame) {
  //     } else {
  //       if currentSettingsGroup.HasVars(this.m_isPreGame) {
  //         currentSubcategory.label = currentSettingsGroup.GetDisplayName();
  //         currentSubcategory.options = currentSettingsGroup.GetVars(this.m_isPreGame);
  //         currentSubcategory.isEmpty = false;
  //         ArrayPush(category.subcategories, currentSubcategory);
  //         category.isEmpty = false;
  //         this.m_settingsListener.Register(currentSettingsGroup.GetPath());
  //       };
  //     };
  //     i += 1;
  //   };
  //   if Equals(category.label, n"UI-Settings-KeyBindings") && !this.IsKeyboardConnected() {
  //     category.isEmpty = true;
  //   };
  //   if !category.isEmpty {
  //     ArrayPush(this.m_data, category);
  //     this.m_settingsListener.Register(settingsGroup.GetPath());
  //   };
  // }

  private final func PopulateSettingsData() -> Void {
    // this.m_settingsListener.Register(n"/mods");
    ArrayClear(this.m_data);
    let mods = ModSettings.GetMods();
    let i = 0;
    while i < ArraySize(mods) {
      let category: SettingsCategory;
      category.label = mods[i];
      category.options = ModSettings.GetVars(mods[i], n"None");
      category.isEmpty = false;
      let categories = ModSettings.GetCategories(mods[i]);
      let j = 0;
      while j < ArraySize(categories) {
        let currentSubcategory: SettingsCategory;
        currentSubcategory.label = categories[j];
        currentSubcategory.options = ModSettings.GetVars(mods[i], categories[j]);
        currentSubcategory.isEmpty = false;
        ArrayPush(category.subcategories, currentSubcategory);
        j += 1;
      }
      // FlightLog.Info("[ModStngsMainGameController] " + NameToString(mods[i]) + ": " + i);
      // let j = 0;
      // while j < ArraySize(currentSubcategory.options) {
      //     FlightLog.Info("var: " + ToString(currentSubcategory.options[j].GetDisplayName()));
      //     j += 1;
      // }
      ArrayPush(this.m_data, category);
      i += 1;
    }
  }

  private final func PopulateCategories(idx: Int32) -> Void {
    let curCategory: SettingsCategory;
    let newData: ref<ListItemData>;
    this.m_selectorCtrl.Clear();
    let i = 0;
    while i < ArraySize(this.m_data) {
        curCategory = this.m_data[i];
        if !curCategory.isEmpty {
            newData = new ListItemData();
            newData.label = GetLocalizedTextByKey(curCategory.label);
            if StrLen(newData.label) == 0 {
                newData.label = ToString(curCategory.label);
            };
            this.m_selectorCtrl.PushData(newData);
        };
        i += 1;
    };
    this.m_selectorCtrl.Refresh();
    if idx >= 0 && idx < ArraySize(this.m_data) {
        this.m_selectorCtrl.SetToggledIndex(idx);
    } else {
        this.m_selectorCtrl.SetToggledIndex(0);
    };
  }

  protected cb func OnSetMenuEventDispatcher(menuEventDispatcher: wref<inkMenuEventDispatcher>) -> Bool {
    this.m_menuEventDispatcher = menuEventDispatcher;
    this.m_menuEventDispatcher.RegisterToEvent(n"OnBack", this, n"OnBack");
  }

  protected cb func OnBack(userData: ref<IScriptable>) -> Bool {
    // Back first ends typing into a text row, putting its text back
    if this.IsTypingInRow() {
      this.m_textRow.EndEdit(true);
      return true;
    }
    // Back first leaves the search bar, as in the mod.io browser; the next one closes the page
    if this.m_searchFocused {
      this.LoseSearchFocus();
      return true;
    }
    // if !StatusEffectSystem.ObjectHasStatusEffectWithTag(this.GetPlayerControlledObject(), n"LockInHubMenu") {
      this.m_closeSettingsRequest = true;
      this.CheckSettings();
    // };
  }

  private final func RequestClose() -> Void {
    this.m_menuEventDispatcher.SpawnEvent(n"OnCloseModSettingsScreen");
  }

  // Asks before restoring defaults; only the currently selected mod is affected
  private final func RequestRestoreDefaults() -> Void {
    let index: Int32 = this.m_selectorCtrl.GetToggledIndex();
    if IsDefined(this.m_confirmationToken) || index < 0 || index >= ArraySize(this.m_data) {
      return;
    };
    this.m_pendingDefaultsMod = this.m_data[index].label;
    let modLabel: String = GetLocalizedTextByKey(this.m_pendingDefaultsMod);
    if StrLen(modLabel) == 0 {
      modLabel = ToString(this.m_pendingDefaultsMod);
    };
    let title: String = GetLocalizedTextByKey(n"UI-UserActions-RestoreDefaults");
    if StrLen(title) == 0 {
      title = "Restore Defaults";
    };
    let message: String = StrReplace(GetLocalizedTextByKey(n"UI-ModSettings-RestoreDefaults-Confirm"), "{mod}", modLabel);
    this.m_confirmationToken = GenericMessageNotification.Show(this, title, message, GenericMessageNotificationType.YesNo);
    this.m_confirmationToken.RegisterListener(this, n"OnRestoreDefaultsConfirmed");
    // this.m_settings.RequestRestoreDefaultDialog(this.m_isPreGame, false, groupPath);
  }

  protected cb func OnRestoreDefaultsConfirmed(data: ref<inkGameNotificationData>) -> Bool {
    let result: ref<GenericMessageNotificationCloseData> = data as GenericMessageNotificationCloseData;
    this.m_confirmationToken = null;
    if IsDefined(result) && Equals(result.result, GenericMessageNotificationResult.Yes) {
      ModSettings.RestoreDefaults(this.m_pendingDefaultsMod);
    };
  }

  protected cb func OnResetConfirmed(data: ref<inkGameNotificationData>) -> Bool {
    let result: ref<GenericMessageNotificationCloseData> = data as GenericMessageNotificationCloseData;
    this.m_confirmationToken = null;
    if IsDefined(result) && Equals(result.result, GenericMessageNotificationResult.Yes) {
      this.m_resetSettingsRequest = true;
      this.CheckSettings();
    };
  }

  private final func CheckSettings() -> Void {
    if this.m_resetSettingsRequest {
      this.CheckRejectSettings();
    } else {
      this.CheckAcceptSettings();
    };
  }

  private final func CheckRejectSettings() -> Void {
    ModSettings.RejectChanges();
    this.m_resetSettingsRequest = false;
    // if this.m_settings.NeedsConfirmation() {
    //   this.m_settings.RejectChanges();
    // } else {
    //   if this.m_settings.NeedsRestartToApply() {
    //     this.m_settings.RejectRestartToApply();
    //   } else {
    //     if this.m_settings.NeedsLoadLastCheckpoint() {
    //       this.m_settings.RejectLoadLastCheckpointChanges();
    //     } else {
    //       this.m_resetSettingsRequest = false;
          if this.m_closeSettingsRequest {
            this.m_closeSettingsRequest = false;
            this.RequestClose();
          };
    //     };
    //   };
    // };
  }

  private final func CheckAcceptSettings() -> Void {
    ModSettings.AcceptChanges();
    // if this.m_settings.WasModifiedSinceLastSave() {
    //   if this.m_settings.NeedsConfirmation() {
    //     this.m_settings.RequestConfirmationDialog();
    //   } else {
    //     if this.m_settings.NeedsRestartToApply() {
    //       this.m_settings.RequestNeedsRestartDialog();
    //     } else {
    //       if this.m_settings.NeedsLoadLastCheckpoint() {
    //         this.m_settings.RequestLoadLastCheckpointDialog();
    //       } else {
    //         this.GetSystemRequestsHandler().RequestSaveUserSettings();
            if this.m_closeSettingsRequest {
              this.m_closeSettingsRequest = false;
              this.RequestClose();
            };
    //       };
    //     };
    //   };
    // } else {
    //   if this.m_closeSettingsRequest {
    //     this.m_closeSettingsRequest = false;
    //     this.RequestClose();
    //   };
    // };
  }

  protected cb func OnMenuChanged(index: Int32, target: ref<ListItemController>) -> Bool {
    this.PlaySound(n"Button", n"OnPress");
    // picking a mod leaves the search for that mod's page
    this.ClearSearch();
    this.PopulateCategorySettingsOptions(index);
    (inkWidgetRef.GetController(this.m_scrollPanel) as inkScrollController).SetScrollPosition(0.00);
    // this.m_settings.SetMenuIndex(index);
  }

  protected cb func OnApplyButtonReleased(controller: wref<inkButtonController>) -> Bool {
    this.OnApplyButton();
  }

  protected cb func OnResetButtonReleased(controller: wref<inkButtonController>) -> Bool {
    this.OnResetButton();
  }

  protected cb func OnBenchmarkButtonReleased(controller: wref<inkButtonController>) -> Bool {
    if this.IsBenchmarkPossible() {
      this.RunGraphicsBenchmark();
    };
  }

  protected cb func OnDefaultButtonReleased(controller: wref<inkButtonController>) -> Bool {
    this.RequestRestoreDefaults();
  }

  protected cb func OnLocalizationChanged(evt: ref<inkLocalizationChangedEvent>) -> Bool {
    let idx: Int32 = this.m_selectorCtrl.GetToggledIndex();
    this.ForgetSearchMatches();
    this.PopulateCategories(idx);
    this.PopulateCategorySettingsOptions(idx);
    this.PopulateHints();
  }

  private final func PopulateHints() -> Void {
    this.m_buttonHintsController.ClearButtonHints();
    this.m_buttonHintsController.AddButtonHint(n"select", "UI-UserActions-Select");
    this.m_buttonHintsController.AddButtonHint(n"back", "Common-Access-Close");
    if this.IsTypingInRow() {
      return;
    };
    if !this.m_searchFocused {
      this.m_buttonHintsController.AddButtonHint(n"controller_settings", "UI-Modio-FiltersSorting-Search");
    };
    // Defaults resets the selected mod, which is unclear while the results span several
    if !this.m_isDlcSettings && !this.IsSearching() {
      this.m_buttonHintsController.AddButtonHint(n"restore_default_settings", "UI-UserActions-RestoreDefaults");
    };
  }

  private final func OnApplyButton() -> Void {
    this.m_isKeybindingAlertEnabled = this.m_settings.GetMenuIndex() == 8;
    if !this.IsApplyButtonEnabled() {
      return;
    };
    // Log("OnApplyButton");
    if this.m_settings.NeedsConfirmation() {
      this.m_settings.ConfirmChanges();
    } else {
      this.CheckSettings();
    };
  }

  // Asks before discarding the unsaved changes
  private final func OnResetButton() -> Void {
    if !this.IsResetButtonEnabled() || IsDefined(this.m_confirmationToken) {
      return;
    };
    // Log("OnResetButton");
    this.m_confirmationToken = GenericMessageNotification.Show(this, GetLocalizedTextByKey(n"UI-ModSettings-Reset"), GetLocalizedTextByKey(n"UI-ModSettings-Reset-Confirm"), GenericMessageNotificationType.YesNo);
    this.m_confirmationToken.RegisterListener(this, n"OnResetConfirmed");
  }
  
  protected func ScrollToMod(ratio: Float) {
    let mod_flex = this.GetWidget(n"mod_settings/mod_flex");
    let mod_scroller = mod_flex.GetController() as inkScrollController;
    if IsDefined(mod_scroller) {
      mod_scroller.SetScrollPosition(ratio);
    }
  }

  protected cb func OnButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
    let currentToggledIndex: Int32;
    let listSize: Int32 = this.m_selectorCtrl.Size();
    if this.IsTypingInRow() {
      // keys typed into the row are not the page's shortcuts; a click elsewhere ends typing and keeps the text
      if (evt.IsAction(n"click") || evt.IsAction(n"tap")) && evt.GetCurrentTarget() != this.m_textRow.GetInput() {
        if this.m_ignoreNextTextUnfocus {
          this.m_ignoreNextTextUnfocus = false;
        } else {
          this.m_textRow.EndEdit(false);
        };
      };
      return false;
    };
    if this.m_searchFocused {
      // keys typed into the bar are not the page's shortcuts; a click elsewhere leaves the bar
      if (evt.IsAction(n"click") || evt.IsAction(n"tap")) && evt.GetCurrentTarget() != this.m_searchInput {
        if this.m_ignoreNextUnfocus {
          this.m_ignoreNextUnfocus = false;
        } else {
          this.LoseSearchFocus();
        };
      };
      return false;
    };
    if evt.IsAction(n"controller_settings") {
      this.FocusSearch(false);
    } else if evt.IsAction(n"prior_menu") {
      currentToggledIndex = this.m_selectorCtrl.GetToggledIndex();
      if currentToggledIndex < 1 {
        this.m_selectorCtrl.SetToggledIndex(listSize - 1);
        this.ScrollToMod(1.0);
      } else {
        this.m_selectorCtrl.SetToggledIndex(currentToggledIndex - 1);
        this.ScrollToMod(Cast<Float>(currentToggledIndex - 1) / Cast<Float>(listSize - 1));
      };
    } else {
      if evt.IsAction(n"next_menu") {
        currentToggledIndex = this.m_selectorCtrl.GetToggledIndex();
        if currentToggledIndex >= this.m_selectorCtrl.Size() - 1 {
          this.m_selectorCtrl.SetToggledIndex(0);
          this.ScrollToMod(0.0);
        } else {
          this.m_selectorCtrl.SetToggledIndex(currentToggledIndex + 1);
          this.ScrollToMod(Cast<Float>(currentToggledIndex + 1) / Cast<Float>(listSize - 1));
        };
      } else {
        if evt.IsAction(n"restore_default_settings") {
          if !this.IsSearching() {
            this.RequestRestoreDefaults();
          };
        } else {
            return false;
        };
      };
    };
  }

  protected cb func OnSettingHoverOver(evt: ref<inkPointerEvent>) -> Bool {
    let descriptionName: CName;
    let description: String;
    let params: ref<inkTextParams>;
    let updatePolicy: ConfigVarUpdatePolicy;
    if !IsDefined(evt) {
      return false;
    }
    let target = evt.GetCurrentTarget();
    if !IsDefined(target) {
      return false;
    }
    let currentItem = target.GetController() as SettingsSelectorController;
    if IsDefined(currentItem) {
      descriptionName = currentItem.GetDescription();
      description = GetLocalizedTextByKey(descriptionName);
      if StrLen(description) == 0 {
          if !Equals(descriptionName, n"None") {
            description = ToString(descriptionName);
          } else {
            description = "";
          }
      };
      updatePolicy = currentItem.GetVarUpdatePolicy();
      if Equals(updatePolicy, ConfigVarUpdatePolicy.ConfirmationRequired) {
        params = new inkTextParams();
        params.AddString("description", description);
        params.AddLocalizedString("additional_text", "LocKey#76947");
        inkTextRef.SetLocalizedTextScript(this.m_descriptionText, "LocKey#76949", params);
      } else {
        if Equals(updatePolicy, ConfigVarUpdatePolicy.RestartRequired) {
          params = new inkTextParams();
          params.AddString("description", description);
          params.AddLocalizedString("additional_text", "LocKey#76948");
          inkTextRef.SetLocalizedTextScript(this.m_descriptionText, "LocKey#76949", params);
        } else {
          inkTextRef.SetText(this.m_descriptionText, description, params);
        };
      };
      inkWidgetRef.SetVisible(this.m_descriptionText, true);
    };
  }

  protected cb func OnSettingHoverOut(evt: ref<inkPointerEvent>) -> Bool {
    inkWidgetRef.SetVisible(this.m_descriptionText, false);
  }

  // rows spawned in the first frame, and in each frame after until the page is complete: enough to fill the screen
  private static func RowsPerFrame() -> Int32 = 30;

  private final func QueueHeader(label: CName) -> Void {
    ArrayPush(this.m_pendingHeaders, label);
    ArrayPush(this.m_pendingOptions, null);
  }

  // the options a mod shows, as rows to spawn
  private final func PopulateOptions(options: array<ref<ConfigVar>>) -> Void {
    for option in options {
      if IsDefined(option) && option.IsVisible() {
        ArrayPush(this.m_pendingHeaders, n"None");
        ArrayPush(this.m_pendingOptions, option);
      };
    };
  }

  private final func SpawnHeader(label: CName) -> Void {
    let categoryController = this.SpawnFromLocal(inkWidgetRef.Get(this.m_settingsOptionsList), n"settingsCategory").GetController() as SettingsCategoryController;
    if IsDefined(categoryController) {
      categoryController.Setup(label);
    };
  }

  private final func SpawnOption(currentSettingsItem: ref<ConfigVar>) -> Void {
    let currentItem: wref<SettingsSelectorController>;
    let list = inkWidgetRef.Get(this.m_settingsOptionsList);
    // a String setting shares the game's Name type with key bindings: its own row, told apart by its class
    let text = currentSettingsItem as ModConfigVarString;
    if IsDefined(text) {
      let row = this.SpawnFromLocal(list, n"settingsSelectorString");
      currentItem = row.GetController() as SettingsSelectorController;
      if IsDefined(currentItem) {
        currentItem.Setup(currentSettingsItem, this.m_isPreGame);
        let typing = new ModStngsTextRowController();
        row.AttachController(typing, true);
        typing.Setup(row, text, this);
        currentItem.RegisterToCallback(n"OnHoverOver", this, n"OnSettingHoverOver");
        currentItem.RegisterToCallback(n"OnHoverOut", this, n"OnSettingHoverOut");
        ArrayPush(this.m_settingsElements, currentItem);
      };
      return;
    };
    switch currentSettingsItem.GetType() {
      case ConfigVarType.Bool:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorBool").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.Int:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorInt").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.Float:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorFloat").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.Name:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorKeyBinding").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.IntList:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorIntList").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.FloatList:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorFloatList").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.StringList:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorStringList").GetController() as SettingsSelectorController;
        break;
      case ConfigVarType.NameList:
        currentItem = this.SpawnFromLocal(list, n"settingsSelectorNameList").GetController() as SettingsSelectorController;
        break;
      default:
    };
    if IsDefined(currentItem) {
      currentItem.Setup(currentSettingsItem, this.m_isPreGame);
      currentItem.RegisterToCallback(n"OnHoverOver", this, n"OnSettingHoverOver");
      currentItem.RegisterToCallback(n"OnHoverOut", this, n"OnSettingHoverOut");
      ArrayPush(this.m_settingsElements, currentItem);
    };
  }

  private static func StaleRowsPerFrame() -> Int32 = 60;

  // hides every row the list holds; SpawnQueuedRows removes them a batch a frame
  private final func HideRows() -> Void {
    let list = inkWidgetRef.Get(this.m_settingsOptionsList) as inkCompoundWidget;
    this.m_staleRows = list.GetNumChildren();
    let i = 0;
    while i < this.m_staleRows {
      list.GetWidgetByIndex(i).SetVisible(false);
      i += 1;
    };
  }

  // removes a batch of the previous page's rows, the last first, so the rows after them move least
  private final func RemoveStaleRows() -> Void {
    let list = inkWidgetRef.Get(this.m_settingsOptionsList) as inkCompoundWidget;
    let n = Min(ModStngsMainGameController.StaleRowsPerFrame(), this.m_staleRows);
    while n > 0 {
      this.m_staleRows -= 1;
      list.RemoveChildByIndex(this.m_staleRows);
      n -= 1;
    };
  }

  // spawns the next batch of queued rows (and from the second frame on removes a batch of the previous page's), and
  // queues the batch after for the next frame
  private final func SpawnQueuedRows() -> Void {
    let end = Min(this.m_pendingNext + ModStngsMainGameController.RowsPerFrame(), ArraySize(this.m_pendingOptions));
    while this.m_pendingNext < end {
      let option = this.m_pendingOptions[this.m_pendingNext];
      if IsDefined(option) {
        this.SpawnOption(option);
      } else {
        this.SpawnHeader(this.m_pendingHeaders[this.m_pendingNext]);
      };
      this.m_pendingNext += 1;
    };
    if this.m_pendingNext < ArraySize(this.m_pendingOptions) || this.m_staleRows > 0 {
      let evt = new ModStngsSpawnRowsEvent();
      evt.generation = this.m_spawnGeneration;
      this.QueueEvent(evt);
    } else {
      ArrayClear(this.m_pendingHeaders);
      ArrayClear(this.m_pendingOptions);
      this.m_pendingNext = 0;
    };
  }

  protected cb func OnSpawnRows(evt: ref<ModStngsSpawnRowsEvent>) -> Bool {
    if evt.generation == this.m_spawnGeneration {
      this.RemoveStaleRows();
      this.SpawnQueuedRows();
    };
  }

  // whether rows are still spawning (for the test tools)
  public final func IsSpawningRows() -> Bool = ArraySize(this.m_pendingOptions) > 0 || this.m_staleRows > 0;

  private final func PopulateCategorySettingsOptions(idx: Int32) -> Void {
    let i: Int32;
    let settingsCategory: SettingsCategory;
    // the rows go: a row being typed into keeps its text
    if this.IsTypingInRow() {
      this.m_textRow.EndEdit(false);
    };
    ArrayClear(this.m_settingsElements);
    ArrayClear(this.m_pendingHeaders);
    ArrayClear(this.m_pendingOptions);
    this.m_pendingNext = 0;
    this.m_spawnGeneration += 1;
    this.HideRows();
    inkTextRef.SetText(this.m_descriptionText, "");
    inkWidgetRef.SetVisible(this.m_descriptionText, false);
    if this.IsSearching() {
      this.PopulateSearchResults();
      this.SpawnQueuedRows();
      return;
    };
    if idx < 0 {
      idx = this.m_selectorCtrl.GetToggledIndex();
    };
    // no mod registers settings, or the list is not toggled yet
    if idx < 0 || idx >= ArraySize(this.m_data) {
      return;
    };
    settingsCategory = this.m_data[idx];
    this.PopulateOptions(settingsCategory.options);
    i = 0;
    while i < ArraySize(settingsCategory.subcategories) {
      this.QueueHeader(settingsCategory.subcategories[i].label);
      this.PopulateOptions(settingsCategory.subcategories[i].options);
      i += 1;
    };
    this.SpawnQueuedRows();
    this.m_selectorCtrl.SetSelectedIndex(idx);
  }

  // Search: every mod's settings whose name, description, mod or category hold all the words typed, under a
  // "Mod · Category" header each, as live rows (changes go through Apply, Reset and Back as on a mod's page).

  public final func IsSearching() -> Bool = ArraySize(this.m_searchTerms) > 0;

  public final func IsSearchFocused() -> Bool = this.m_searchFocused;

  public final func GetUserSettings() -> ref<UserSettings> = this.m_settings;

  public final func IsTypingInRow() -> Bool = IsDefined(this.m_textRow) && this.m_textRow.IsEditing();

  // a text row began typing (ModStngsTextRowController.BeginEdit): one row at a time, and not with the search bar
  public final func OnTextRowEditBegin(row: ref<ModStngsTextRowController>) -> Void {
    if IsDefined(this.m_textRow) && this.m_textRow != row {
      this.m_textRow.EndEdit(false);
    };
    this.LoseSearchFocus();
    this.m_textRow = row;
    this.m_ignoreNextTextUnfocus = true;
    this.PopulateHints();
  }

  public final func OnTextRowEditEnd(row: ref<ModStngsTextRowController>) -> Void {
    if this.m_textRow == row {
      this.m_textRow = null;
      this.m_ignoreNextTextUnfocus = false;
    };
    this.PopulateHints();
  }

  private final func FindSearchWidgets() -> Void {
    let root = this.GetRootCompoundWidget();
    this.m_searchBar = root.GetWidget(n"mod_settings/search_bar");
    this.m_searchInput = root.GetWidget(n"mod_settings/search_bar/SearchContent/TextContent/search_input") as inkTextInput;
    this.m_searchPlaceholder = root.GetWidget(n"mod_settings/search_bar/SearchContent/TextContent/search_placeholder") as inkText;
  }

  protected cb func OnSearchBarRelease(evt: ref<inkPointerEvent>) -> Bool {
    if evt.IsAction(n"click") || evt.IsAction(n"tap") {
      this.FocusSearch(true);
    };
  }

  private final func FocusSearch(fromClick: Bool) -> Void {
    if this.m_searchFocused {
      return;
    };
    if !IsDefined(this.m_searchInput) {
      this.FindSearchWidgets();
    };
    this.m_searchInput.RequestFocus();
    this.m_searchFocused = true;
    this.m_ignoreNextUnfocus = fromClick;
    this.m_searchPlaceholder.SetVisible(false);
    // a hovered row takes A/D and the arrows as its own shortcuts: none while typing
    inkWidgetRef.SetInteractive(this.m_settingsOptionsList, false);
    this.PopulateHints();
    this.PlaySound(n"Button", n"OnPress");
  }

  private final func LoseSearchFocus() -> Void {
    if !this.m_searchFocused {
      return;
    };
    this.m_searchInput.RequestUnfocus();
    this.m_searchFocused = false;
    this.m_ignoreNextUnfocus = false;
    this.m_searchPlaceholder.SetVisible(StrLen(this.SearchText()) == 0);
    inkWidgetRef.SetInteractive(this.m_settingsOptionsList, true);
    this.PopulateHints();
  }

  private final func SearchText() -> String = this.m_searchInput.GetText();

  // empties the bar and goes back to the mod pages
  private final func ClearSearch() -> Void {
    this.LoseSearchFocus();
    if StrLen(this.SearchText()) > 0 {
      this.m_searchInput.SetText("");
    };
    this.m_searchPlaceholder.SetVisible(true);
    this.SetSearchTerms([]);
  }

  protected cb func OnSearchTextChanged(text: String) -> Bool {
    let terms: array<String>;
    if !this.m_searchFocused {
      this.m_searchPlaceholder.SetVisible(StrLen(text) == 0);
    };
    // one letter matches nearly every setting and spawns a row for each: results start at two
    if StrLen(text) >= 2 {
      for word in StrSplit(StrLower(text), " ") {
        if StrLen(word) > 0 {
          ArrayPush(terms, word);
        };
      };
    };
    this.SetSearchTerms(terms);
  }

  private final func SetSearchTerms(terms: array<String>) -> Void {
    let wasSearching = this.IsSearching();
    if Equals(ModStngsMainGameController.Joined(terms), ModStngsMainGameController.Joined(this.m_searchTerms)) {
      return;
    };
    this.m_searchTerms = terms;
    this.ForgetSearchMatches();
    // Defaults resets the selected mod, which is unclear while the results span several
    inkWidgetRef.SetVisible(this.m_defaultButton, !this.IsSearching());
    if NotEquals(wasSearching, this.IsSearching()) {
      this.PopulateHints();
      this.DimModList(this.IsSearching());
    };
    this.PopulateCategorySettingsOptions(-1);
    (inkWidgetRef.GetController(this.m_scrollPanel) as inkScrollController).SetScrollPosition(0.00);
  }

  // While results show, the mod list stands aside: no entry looks like the open page (SettingsCategoryItem's
  // "Selected" state), and the names turn grey and fade. A name's colour and opacity are bound to the style
  // (MenuLabel.MainColor and MainOpacity in hub_menu_style.inkstyle), which wins over opacity set on the entry, the
  // list or its scroll area, and its HDR red still read bright at 0.3: the bindings are swapped while searching and
  // put back after, as the game's own sliders rebind their colours.
  private final func DimModList(dim: Bool) -> Void {
    let list = this.GetRootCompoundWidget().GetWidget(n"mod_settings/mod_flex/mod_scroller/mods") as inkCompoundWidget;
    if !IsDefined(list) {
      return;
    };
    let toggled = this.m_selectorCtrl.GetToggledIndex();
    let i = 0;
    while i < list.GetNumChildren() {
      let item = list.GetWidgetByIndex(i) as inkCompoundWidget;
      item.SetState(!dim && i == toggled ? n"Selected" : n"Default");
      let name = item.GetWidget(n"txtValueHighlight");
      if dim {
        name.BindProperty(n"tintColor", n"MainColors.Grey");
        name.UnbindProperty(n"opacity");
        name.SetOpacity(0.4);
      } else {
        name.BindProperty(n"tintColor", n"MenuLabel.MainColor");
        name.BindProperty(n"opacity", n"MenuLabel.MainOpacity");
      };
      i += 1;
    };
  }

  private static func Joined(words: array<String>) -> String {
    let out = "";
    for word in words {
      out += word + " ";
    };
    return out;
  }

  // a name or key as the page shows it: its localized text, or the name itself when it is not a key
  private static func Shown(label: CName) -> String {
    let text = GetLocalizedTextByKey(label);
    return StrLen(text) > 0 ? text : NameToString(label);
  }

  private final func Matches(v: ref<ConfigVar>, context: String) -> Bool {
    if !IsDefined(v) {
      return false;
    };
    let description = Equals(v.GetDescription(), n"None") ? "" : ModStngsMainGameController.Shown(v.GetDescription());
    let text = StrLower(ModStngsMainGameController.Shown(v.GetDisplayName()) + " " + description + " " + context);
    for term in this.m_searchTerms {
      if StrFindFirst(text, term) < 0 {
        return false;
      };
    };
    return true;
  }

  private final func ForgetSearchMatches() -> Void {
    ArrayClear(this.m_matchGroups);
    ArrayClear(this.m_matchNames);
    ArrayClear(this.m_matchFlags);
  }

  // whether each setting in m_data matches the search text. A setting matched before keeps its result: m_data is
  // in the same order each time it is read, with only hidden dependents left out, so the previous results are
  // walked alongside, a short way ahead for the ones that were left out
  private final func ComputeSearchMatches() -> Void {
    ArrayClear(this.m_nextGroups);
    ArrayClear(this.m_nextNames);
    ArrayClear(this.m_nextFlags);
    this.m_matchWalk = 0;
    for mod in this.m_data {
      let modLabel = ModStngsMainGameController.Shown(mod.label);
      for v in mod.options {
        this.MatchOne(v, modLabel);
      };
      for sub in mod.subcategories {
        let context = modLabel + " " + ModStngsMainGameController.Shown(sub.label);
        for v in sub.options {
          this.MatchOne(v, context);
        };
      };
    };
    this.m_matchGroups = this.m_nextGroups;
    this.m_matchNames = this.m_nextNames;
    this.m_matchFlags = this.m_nextFlags;
  }

  private final func MatchOne(v: ref<ConfigVar>, context: String) -> Void {
    let group = IsDefined(v) ? v.GetGroupPath() : n"None";
    let name = IsDefined(v) ? v.GetName() : n"None";
    let end = Min(this.m_matchWalk + 64, ArraySize(this.m_matchNames));
    let j = this.m_matchWalk;
    while j < end && !(Equals(this.m_matchNames[j], name) && Equals(this.m_matchGroups[j], group)) {
      j += 1;
    };
    let matched: Bool;
    if j < end {
      matched = this.m_matchFlags[j];
      this.m_matchWalk = j + 1;
    } else {
      matched = this.Matches(v, context);
    };
    ArrayPush(this.m_nextGroups, group);
    ArrayPush(this.m_nextNames, name);
    ArrayPush(this.m_nextFlags, matched);
  }

  // past this many results the rest are counted, not shown: spawning and clearing every row of a search that
  // matched 2,400 settings stopped the game for over a second
  private static func SearchRowCap() -> Int32 = 100;

  private final func PopulateSearchResults() -> Void {
    this.ComputeSearchMatches();
    let cap = ModStngsMainGameController.SearchRowCap();
    let count = 0;
    let shown = 0;
    let k = 0;
    for mod in this.m_data {
      let modLabel = ModStngsMainGameController.Shown(mod.label);
      let found: array<ref<ConfigVar>>;
      for v in mod.options {
        if this.m_matchFlags[k] && IsDefined(v) && v.IsVisible() {
          ArrayPush(found, v);
        };
        k += 1;
      };
      shown += this.QueueResults(modLabel, found, cap - shown);
      count += ArraySize(found);
      for sub in mod.subcategories {
        ArrayClear(found);
        for v in sub.options {
          if this.m_matchFlags[k] && IsDefined(v) && v.IsVisible() {
            ArrayPush(found, v);
          };
          k += 1;
        };
        shown += this.QueueResults(modLabel + " · " + ModStngsMainGameController.Shown(sub.label), found, cap - shown);
        count += ArraySize(found);
      };
    };
    if count == 0 {
      this.QueueHeader(StringToName(GetLocalizedText("UI-ModSettings-NoResults")));
    } else if count > shown {
      // first, where it is seen: that more match than are shown
      let more = GetLocalizedText("UI-ModSettings-MoreResults");
      more = StrReplace(more, "{shown}", ToString(shown));
      more = StrReplace(more, "{total}", ToString(count));
      ArrayInsert(this.m_pendingHeaders, 0, StringToName(more));
      ArrayInsert(this.m_pendingOptions, 0, null);
    };
  }

  // queues up to room of the found settings under a header (not a localization key, so the page's
  // SettingsCategoryController shows it as it is); how many it queued
  private final func QueueResults(label: String, found: array<ref<ConfigVar>>, room: Int32) -> Int32 {
    let n = Min(room, ArraySize(found));
    if n <= 0 {
      return 0;
    };
    this.QueueHeader(StringToName(label));
    let i = 0;
    while i < n {
      ArrayPush(this.m_pendingHeaders, n"None");
      ArrayPush(this.m_pendingOptions, found[i]);
      i += 1;
    };
    return n;
  }

}

// mod_settings/ModSettingsNotificationListener.reds


// public class ModSettingsNotificationListener extends ConfigNotificationListener {

//   private let m_ctrl: wref<ModStngsMainGameController>;

//   public final func RegisterController(ctrl: ref<ModStngsMainGameController>) -> Void {
//     this.m_ctrl = ctrl;
//   }

//   public func OnNotify(status: ConfigNotificationType) -> Void {
//     LogChannel(n"DEBUG", "SettingsNotificationListener::OnNotify");
//     this.m_ctrl.OnSettingsNotify(status);
//   }
// }

// public class ModSettingsVarListener extends ConfigVarListener {

//   private let m_ctrl: wref<ModStngsMainGameController>;

//   public final func RegisterController(ctrl: ref<ModStngsMainGameController>) -> Void {
//     this.m_ctrl = ctrl;
//   }

//   public func OnVarModified(groupPath: CName, varName: CName, varType: ConfigVarType, reason: ConfigChangeReason) -> Void {
//     LogChannel(n"DEBUG", "ModSettingsVarListener::OnVarModified");
//     this.m_ctrl.OnVarModified(groupPath, varName, varType, reason);
//   }
// }

// mod_settings/SelectorControllers/ModStngsSelectorControllerBool.reds

public class ModStngsSelectorControllerBool extends SettingsSelectorController {
  protected let m_onState: inkWidgetRef;
  protected let m_offState: inkWidgetRef;
  protected let m_onStateBody: inkWidgetRef;
  protected let m_offStateBody: inkWidgetRef;

  public func Setup(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
    super.Setup(entry, isPreGame);
  }

  public func Refresh() -> Void {
    let buttonLogic: ref<inkButtonController>;
    let value: Bool;
    let realValue: ref<ModConfigVarBool> = this.m_SettingsEntry as ModConfigVarBool;
    super.Refresh();
    value = realValue.GetValue();
    inkWidgetRef.SetVisible(this.m_onState, value);
    inkWidgetRef.SetVisible(this.m_offState, !value);
    buttonLogic = inkWidgetRef.GetControllerByType(this.m_onState, n"inkButtonController") as inkButtonController;
    if IsDefined(buttonLogic) {
      buttonLogic.SetEnabled(!this.m_SettingsEntry.IsDisabled());
    };
    buttonLogic = inkWidgetRef.GetControllerByType(this.m_offState, n"inkButtonController") as inkButtonController;
    if IsDefined(buttonLogic) {
      buttonLogic.SetEnabled(!this.m_SettingsEntry.IsDisabled());
    };
  }

  protected cb func OnInitialize() -> Bool {
    super.OnInitialize();
    if inkWidgetRef.IsValid(this.m_offStateBody) {
      inkWidgetRef.RegisterToCallback(this.m_offStateBody, n"OnRelease", this, n"OnLeft");
    };
    if inkWidgetRef.IsValid(this.m_onStateBody) {
      inkWidgetRef.RegisterToCallback(this.m_onStateBody, n"OnRelease", this, n"OnRight");
    };
    if inkWidgetRef.IsValid(this.m_Raycaster) {
      this.RegisterToCallback(n"OnRelease", this, n"OnShortcutPress");
    };
  }

  private func AcceptValue(forward: Bool) -> Void {
    let boolValue: ref<ModConfigVarBool> = this.m_SettingsEntry as ModConfigVarBool;
    boolValue.Toggle();
    this.Refresh();
  }
}

// mod_settings/SelectorControllers/ModStngsSelectorControllerFloat.reds

public class ModStngsSelectorControllerFloat extends SettingsSelectorControllerRange {
  public let m_newValue: Float;
  private let m_sliderWidget: inkWidgetRef;
  private let m_sliderController: wref<inkSliderController>;

  public func Setup(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
    let value: ref<ModConfigVarFloat>;
    super.Setup(entry, isPreGame);
    value = this.m_SettingsEntry as ModConfigVarFloat;
    this.m_sliderController = inkWidgetRef.GetControllerByType(this.m_sliderWidget, n"inkSliderController") as inkSliderController;
    this.m_sliderController.Setup(value.GetMinValue(), value.GetMaxValue(), this.m_newValue, value.GetStepValue());
    this.m_sliderController.RegisterToCallback(n"OnSliderValueChanged", this, n"OnSliderValueChanged");
    this.m_sliderController.RegisterToCallback(n"OnSliderHandleReleased", this, n"OnHandleReleased");
  }

  protected cb func OnSliderValueChanged(sliderController: wref<inkSliderController>, progress: Float, value: Float) -> Bool {
    this.m_newValue = value;
    this.Refresh();
  }

  protected cb func OnHandleReleased() -> Bool {
    let value: ref<ModConfigVarFloat> = this.m_SettingsEntry as ModConfigVarFloat;
    value.SetValue(this.m_newValue);
  }

  private func RegisterShortcutCallbacks() -> Void {
    super.RegisterShortcutCallbacks();
    this.RegisterToCallback(n"OnRepeat", this, n"OnShortcutRepeat");
  }

  private func ChangeValue(forward: Bool) -> Void {
    let value: ref<ModConfigVarFloat> = this.m_SettingsEntry as ModConfigVarFloat;
    let step: Float = forward ? value.GetStepValue() : -value.GetStepValue();
    this.m_newValue = ClampF(this.m_newValue + step, value.GetMinValue(), value.GetMaxValue());
    this.Refresh();
  }

  private func AcceptValue(forward: Bool) -> Void {
    let value: ref<ModConfigVarFloat> = this.m_SettingsEntry as ModConfigVarFloat;
    if value.GetValue() == this.m_newValue {
      this.ChangeValue(forward);
    };
    value.SetValue(this.m_newValue);
    this.Refresh();
  }

  public func Refresh() -> Void {
    super.Refresh();
    this.UpdateValueTextLanguageResources();
    let value = this.m_SettingsEntry as ModConfigVarFloat;
    let step = value.GetStepValue();
    let prec = 1;
    if (step < 0.1) {
      prec = 2;
    }
    if (step < 0.01) {
      prec = 3;
    }
    if (step < 0.001) {
      prec = 4;
    }
    if (step < 0.0001) {
      prec = 5;
    }
    inkTextRef.SetText(this.m_ValueText, FloatToStringPrec(this.m_newValue, prec));
    this.m_sliderController.ChangeValue(this.m_newValue);
  }

  protected cb func OnUpdateValue() -> Bool {
    let value: ref<ModConfigVarFloat> = this.m_SettingsEntry as ModConfigVarFloat;
    this.m_newValue = value.GetValue();
    super.OnUpdateValue();
  }
}

// mod_settings/SelectorControllers/ModStngsSelectorControllerInt.reds

public class ModStngsSelectorControllerInt extends SettingsSelectorControllerRange {
  private let m_newValue: Int32;
  private let m_sliderWidget: inkWidgetRef;
  private let m_sliderController: wref<inkSliderController>;

  public func Setup(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
    let value: ref<ModConfigVarInt32>;
    super.Setup(entry, isPreGame);
    value = this.m_SettingsEntry as ModConfigVarInt32;
    this.m_sliderController = inkWidgetRef.GetControllerByType(this.m_sliderWidget, n"inkSliderController") as inkSliderController;
    this.m_sliderController.Setup(Cast<Float>(value.GetMinValue()), Cast<Float>(value.GetMaxValue()), Cast<Float>(this.m_newValue), Cast<Float>(value.GetStepValue()));
    this.m_sliderController.RegisterToCallback(n"OnSliderValueChanged", this, n"OnSliderValueChanged");
    this.m_sliderController.RegisterToCallback(n"OnSliderHandleReleased", this, n"OnHandleReleased");
  }

  protected cb func OnSliderValueChanged(sliderController: wref<inkSliderController>, progress: Float, value: Float) -> Bool {
    this.m_newValue = Cast<Int32>(value);
    this.Refresh();
  }

  protected cb func OnHandleReleased() -> Bool {
    let value: ref<ModConfigVarInt32> = this.m_SettingsEntry as ModConfigVarInt32;
    value.SetValue(this.m_newValue);
  }

  private func RegisterShortcutCallbacks() -> Void {
    super.RegisterShortcutCallbacks();
    this.RegisterToCallback(n"OnRepeat", this, n"OnShortcutRepeat");
  }

  private func ChangeValue(forward: Bool) -> Void {
    let value: ref<ModConfigVarInt32> = this.m_SettingsEntry as ModConfigVarInt32;
    let step: Int32 = forward ? value.GetStepValue() : -value.GetStepValue();
    this.m_newValue = Clamp(this.m_newValue + step, value.GetMinValue(), value.GetMaxValue());
    this.Refresh();
  }

  private func AcceptValue(forward: Bool) -> Void {
    let value: ref<ModConfigVarInt32> = this.m_SettingsEntry as ModConfigVarInt32;
    if value.GetValue() == this.m_newValue {
      this.ChangeValue(forward);
    };
    value.SetValue(this.m_newValue);
  }

  public func Refresh() -> Void {
    super.Refresh();
    this.UpdateValueTextLanguageResources();
    inkTextRef.SetText(this.m_ValueText, IntToString(this.m_newValue));
    this.m_sliderController.ChangeValue(Cast<Float>(this.m_newValue));
  }

  protected cb func OnUpdateValue() -> Bool {
    let value: ref<ModConfigVarInt32> = this.m_SettingsEntry as ModConfigVarInt32;
    this.m_newValue = value.GetValue();
    super.OnUpdateValue();
  }
}

// mod_settings/SelectorControllers/ModStngsSelectorControllerKeyBinding.reds

// @addField(SettingsSelectorControllerKeyBinding)
// protected let m_listeningForModSettingsInput: Bool;

@wrapMethod(SettingsSelectorControllerKeyBinding)
protected cb func OnKeyBindingEvent(e: ref<KeyBindingEvent>) -> Bool {
  if ModSettings.GetInstance().isActive {
    // if this.m_listeningForModSettingsInput {
    if this.IsListeningForInput() {
      // LogChannel(n"DEBUG", NameToString(e.keyName));
      if !this.IsCancel(e.keyName) {
        this.SetValue(e.keyName);
        this.Refresh();
      } else {
        this.Refresh();
      }
      // this.m_listeningForModSettingsInput = false;
      this.StopListeningForInput();
      inkWidgetRef.SetOpacity(this.m_editView, 0.00);
    }
    // no change
    // return true;
    return false;
  } else {
    return wrappedMethod(e);
  }
}

@wrapMethod(SettingsSelectorControllerKeyBinding)
protected cb func OnRelease(e: ref<inkPointerEvent>) -> Bool {
  if ModSettings.GetInstance().isActive {
    // LogChannel(n"DEBUG", NameToString(e.GetActionName().ToName()));
    if e.IsAction(n"click") {
      inkTextRef.SetLocalizedText(this.m_text, n"UI-Settings-ButtonMappings-Misc-KeyBind");
      inkWidgetRef.SetOpacity(this.m_editView, this.m_editOpacity);
      this.ListenForInput();
      // this.m_listeningForModSettingsInput = true;
    } else {
      if e.IsAction(n"unequip_item") {
        this.ResetValue();
      }
    }
    // no change
    // return true;
  } else {
    return wrappedMethod(e);
  }
}

@wrapMethod(SettingsSelectorControllerKeyBinding)
public func Refresh() -> Void {
  if ModSettings.GetInstance().isActive {
    super.Refresh();
    // these are all fine
    let varName = this.m_SettingsEntry as ModConfigVarKeyBinding;
    if IsDefined(varName) {
      // inkTextRef.SetText(this.m_text, SettingsSelectorControllerKeyBinding.PrepareInputTag(varName.GetValue(), varName.GetGroup().GetName(), varName.GetName()));
      // let key = EnumInt(varName.GetValue());
      // if ((key - 136) <= 19) {
        // inkTextRef.SetText(this.m_text, "<Input key=\""+ NameToString(varName.GetValueName()) +"\"></>");
      // } else {
        inkTextRef.SetText(this.m_text, SettingsSelectorControllerKeyBinding.PrepareInputTag(varName.GetValueName(), n"/key_bindings", varName.GetName()));
      // }
      this.TriggerActionFeedback();
    }
  } else {
    wrappedMethod();
  }
}

@wrapMethod(SettingsSelectorControllerKeyBinding)
private final func SetValue(key: CName) -> Void {
  if ModSettings.GetInstance().isActive {
    let value = this.m_SettingsEntry as ModConfigVarKeyBinding;
    if IsDefined(value) {
      value.SetValueName(key);
    }
  } else {
    wrappedMethod(key);
  }
}

// @wrapMethod(SettingsSelectorControllerKeyBinding)
// private final func ResetValue() -> Void {
//   if ModSettings.GetInstance().isActive {
//     this.GetVar().RestoreDefault()
//   } else {
//     this.GetVar().RestoreDefault();
//   }
// }

// mod_settings/SelectorControllers/ModStngsSelectorControllerListInt.reds

public class ModStngsSelectorControllerListInt extends SettingsSelectorControllerList {
  public func Setup(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
    let data: array<Int32>;
    let value: ref<ModConfigVarEnum>;
    super.Setup(entry, isPreGame);
    value = this.m_SettingsEntry as ModConfigVarEnum;
    data = value.GetValues();
    this.PopulateDots(ArraySize(data));
    this.SelectDot(value.GetIndex());
  }

  private func ChangeValue(forward: Bool) -> Void {
    let value: ref<ModConfigVarEnum> = this.m_SettingsEntry as ModConfigVarEnum;
    let listElements: array<Int32> = value.GetValues();
    let index: Int32 = value.GetIndex();
    let newIndex: Int32 = index + (forward ? 1 : -1);
    if newIndex < 0 {
      newIndex = ArraySize(listElements) - 1;
    } else {
      if newIndex >= ArraySize(listElements) {
        newIndex = 0;
      };
    };
    if index != newIndex {
      value.SetIndex(newIndex);
    };
  }

  public func Refresh() -> Void {
    let index: Int32;
    let value: ref<ModConfigVarEnum>;
    super.Refresh();
    value = this.m_SettingsEntry as ModConfigVarEnum;
    index = value.GetIndex();
    this.UpdateValueTextLanguageResources();
    if !value.ListHasDisplayValues() {
      inkTextRef.SetText(this.m_ValueText, IntToString(value.GetValue()));
    } else {
      let text = GetLocalizedTextByKey(value.GetDisplayValue(index));
      if StrLen(text) == 0 {
        text = ToString(value.GetDisplayValue(index));
      };
      inkTextRef.SetText(this.m_ValueText, text);
    };
    this.SelectDot(index);
  }
}

// mod_settings/SelectorControllers/ModStngsSelectorControllerString.reds

// A String setting's row (ModConfigVarString): the settingsSelectorString library item, the key binding row with the
// mod.io search bar's text input in its value box. The item keeps the game's base SettingsSelectorController (label,
// hover, modified flag, description); this controller, attached at spawn (ModStngsMainGameController.SpawnOption),
// does the typing. Script classes cannot be named in the widget file, so it cannot be the item's own controller.
//
// Clicking the row (or select on a gamepad) types into it, as in the game's mod.io report form. Each change is the
// setting's requested value, so the row shows as modified and is applied and saved with the page, as other rows are.
// Back while typing puts back the text from before; a click elsewhere keeps it. On Windows in Japanese, Korean or
// Chinese the game's IME dialog takes the text instead, as the mod.io report form opens it.
public class ModStngsTextRowController extends inkLogicController {
  private let m_var: wref<ModConfigVarString>;
  private let m_page: wref<ModStngsMainGameController>;
  private let m_input: wref<inkTextInput>;
  private let m_placeholder: wref<inkText>;
  // the text when typing began, for Back
  private let m_textBefore: String;
  private let m_editing: Bool;
  // set while Refresh writes the input, whose OnTextChanged would request the same text back
  private let m_refreshing: Bool;
  private let m_imeOpen: Bool;

  public final func Setup(row: wref<inkWidget>, entry: ref<ModConfigVarString>, page: wref<ModStngsMainGameController>) -> Void {
    this.m_var = entry;
    this.m_page = page;
    let root = row as inkCompoundWidget;
    this.m_input = root.GetWidget(n"layout/container/text_input") as inkTextInput;
    this.m_placeholder = root.GetWidget(n"layout/container/placeholder") as inkText;
    if IsDefined(this.m_placeholder) {
      this.m_placeholder.SetVisible(false);
    }
    if IsDefined(this.m_input) {
      // inset from the box's frame, as the search bar's text is from its own
      this.m_input.SetMargin(inkMargin(16.0, 0.0, 16.0, 0.0));
      this.m_input.SetMaxChars(entry.GetMaxLength());
      this.m_input.RegisterToCallback(n"OnTextChanged", this, n"OnTextChanged");
    }
    // a click lands on the input or its box (both interactive), the row's root is not
    row.RegisterToCallback(n"OnRelease", this, n"OnRowRelease");
    root.GetWidget(n"layout/container").RegisterToCallback(n"OnRelease", this, n"OnRowRelease");
    if IsDefined(this.m_input) {
      this.m_input.RegisterToCallback(n"OnRelease", this, n"OnRowRelease");
    }
    this.Refresh();
  }

  public final func IsEditing() -> Bool = this.m_editing;

  public final func GetInput() -> wref<inkTextInput> = this.m_input;

  // the input shows the setting's requested value (after Reset, Defaults or a change from script)
  public final func Refresh() -> Void {
    if !IsDefined(this.m_var) || !IsDefined(this.m_input) {
      return;
    }
    let text = this.m_var.GetValue();
    if NotEquals(this.m_input.GetText(), text) {
      this.m_refreshing = true;
      this.m_input.SetText(text);
      this.m_refreshing = false;
    }
  }

  protected cb func OnRowRelease(evt: ref<inkPointerEvent>) -> Bool {
    if evt.IsHandled() || !IsDefined(this.m_var) || this.m_var.IsDisabled() {
      return false;
    }
    if (evt.IsAction(n"click") || evt.IsAction(n"tap")) && !this.m_editing {
      this.BeginEdit();
    } else if evt.IsAction(n"unequip_item") && !this.m_editing {
      // the game's rows reset to their default on this key; so does this one
      this.m_var.RestoreDefault();
      this.Refresh();
    }
  }

  public final func BeginEdit() -> Void {
    if this.m_editing || !IsDefined(this.m_input) {
      return;
    }
    this.m_editing = true;
    this.m_textBefore = this.m_var.GetValue();
    this.m_input.RequestFocus();
    this.PlaySound(n"Button", n"OnPress");
    this.m_page.OnTextRowEditBegin(this);
    this.OpenImeIfNeeded();
  }

  // ends typing; cancel puts back the text from before
  public final func EndEdit(cancel: Bool) -> Void {
    if !this.m_editing {
      return;
    }
    this.m_editing = false;
    this.m_input.RequestUnfocus();
    if cancel {
      this.m_var.SetValue(this.m_textBefore);
      this.Refresh();
    }
    this.m_page.OnTextRowEditEnd(this);
  }

  protected cb func OnTextChanged(text: String) -> Bool {
    if this.m_refreshing || !IsDefined(this.m_var) {
      return false;
    }
    this.m_var.SetValue(this.m_input.GetText());
  }

  // the IME dialog, where the game's mod.io report form opens it on Windows: Japanese, Korean and Chinese text
  private final func OpenImeIfNeeded() -> Void {
    let platform = GetPlatformShortName();
    if NotEquals(platform, "windows") && NotEquals(platform, "windowsGDK") || this.m_imeOpen {
      return;
    }
    // the page's own settings: in the main menu there is no player to reach the settings system through
    let language = this.m_page.GetUserSettings().GetVar(n"/language", n"OnScreen") as ConfigVarListName;
    if !IsDefined(language) {
      return;
    }
    // the report form checks ja and ko; the language setting's values are jp-jp and kr-kr
    let lang = language.GetValue();
    if Equals(lang, n"jp-jp") || Equals(lang, n"ja") || Equals(lang, n"kr-kr") || Equals(lang, n"ko")
      || Equals(lang, n"zh-cn") || Equals(lang, n"zh-tw") {
      this.m_imeOpen = true;
      Modio.OpenIMEDialog(this.m_input.GetText(), this, n"OnImeResult", Cast<Int32>(this.m_var.GetMaxLength()));
    }
  }

  protected cb func OnImeResult(text: String, hasResult: Bool) -> Bool {
    this.m_imeOpen = false;
    if hasResult {
      this.m_input.SetText(Modio.SubStrByChar(text, 0, Cast<Int32>(this.m_var.GetMaxLength())));
    }
    this.EndEdit(false);
  }
}

// every path that refreshes a row (Reset, Defaults, a dependency) refreshes a text row's input too
@wrapMethod(SettingsSelectorController)
public func Refresh() -> Void {
  wrappedMethod();
  if IsDefined(this.m_SettingsEntry as ModConfigVarString) {
    let row = this.GetRootWidget().GetControllerByType(n"ModStngsTextRowController") as ModStngsTextRowController;
    if IsDefined(row) {
      row.Refresh();
    }
  }
}


