module SilentSilencersAndKnives

public class SilentSilencersConfig {
  public static func ShouldSilencedGunshotsBeStealthy() -> Bool = true;
  public static func ShouldThrownKnivesBeStealthy() -> Bool = true;
  public static func SilencedGunshotMinDistance() -> Float = 2.0;
  public static func ThrownKnifeMinDistance() -> Float = 2.0;
  public static func AutoDetectionHitCount() -> Int32 = 0;
  public static func BaseDetectionChance() -> Int32 = 0;
  public static func PerHitDetectionChance() -> Int32 = 0;
  public static func SecondsToDetection() -> Int32 = 0;
  // in 2.0 this triggers combat, and probably isn't needed since they react pretty well now
  // public static func SoundStimulusRadius() -> Float = 20.0;
  
  // public static func ClosestEnemySearch() -> Bool = false;
  // public static func SearchAccuracy() -> Float = 0.5;
  // public static func UseDynamicAccuracy() -> Bool = false;

  public static func AfterStealthHitNoKillDebuff() -> Bool = true;
  public static func AfterStealthHitKillDebuff() -> Bool = false;
}

@addField(ScriptedPuppetPS)
public persistent let silentHitCount: Int32;

@wrapMethod(TargetTrackingExtension)
public final static func OnHit(ownerPuppet: wref<ScriptedPuppet>, evt: ref<gameHitEvent>) -> Void {
  let id: TweakDBID;
  let instigator: wref<GameObject>;
  let targetTracker: wref<TargetTrackingExtension>;
  if IsDefined(evt) && IsDefined(evt.attackData) {
    if Equals(evt.attackData.GetAttackType(), gamedataAttackType.Effect) {
      return;
    }

    let weapon: ref<WeaponObject> = evt.attackData.GetWeapon();
    let silencedWeapon: Bool;
    let thrownKnife: Bool;

    if !AttackData.IsMelee(evt.attackData.GetAttackType()) &&
    Equals(TweakDBInterface.GetWeaponItemRecord(ItemID.GetTDBID(evt.attackData.GetWeapon().GetItemID())).ItemType().Type(), gamedataItemType.Wea_Knife) {
      thrownKnife = true;
    }
    
    if IsDefined(weapon) && weapon.IsSilenced() {
      silencedWeapon = true;
    }

    let canStealthHit: Bool = GameInstance.GetStatsSystem(GetGameInstance()).GetStatValue(Cast<StatsObjectID>(evt.attackData.GetWeapon().GetEntityID()), gamedataStatType.CanSilentKill) > 0.00;
    if canStealthHit && !thrownKnife && !AttackData.IsMelee(evt.attackData.GetAttackType()) {
      silencedWeapon = true;
    }

    if SilentSilencersConfig.AfterStealthHitKillDebuff() && (silencedWeapon || thrownKnife) && evt.attackData.HasFlag(hitFlag.WasKillingBlow) {
      let player: ref<GameObject> = GameInstance.GetPlayerSystem(ownerPuppet.GetGame()).GetLocalPlayerMainGameObject();
      StatusEffectHelper.ApplyStatusEffect(player, t"BaseStatusEffect.SilentSilencerDebuff");
    }

    if (silencedWeapon && SilentSilencersConfig.ShouldSilencedGunshotsBeStealthy()) || (thrownKnife && SilentSilencersConfig.ShouldThrownKnivesBeStealthy()) {
      if !IsDefined(ownerPuppet) {
        return;
      };
      instigator = evt.attackData.GetInstigator();
      if !IsDefined(instigator) {
        return;
      };
      if ownerPuppet.GetEntityID() == instigator.GetEntityID() {
        return;
      };
      if ScriptedPuppet.IsPlayerCompanion(instigator) {
        return;
      };
      if !ownerPuppet.IsActive() {
        return;
      };
      if Equals(GameObject.GetAttitudeTowards(ownerPuppet, instigator), EAIAttitude.AIA_Friendly) {
        return;
      };
      if !ownerPuppet.IsAggressive() {
        return;
      };
      if evt.attackData.HasFlag(hitFlag.WasKillingBlow) {
        return;
      };
      if evt.attackData.HasFlag(hitFlag.QuickHack) {
        return;
      };
      if evt.attackData.HasFlag(hitFlag.DealNoDamage) {
        return;
      };

      // Find out if we are auto detecting based on number of hits or chance
      let shouldDetect: Bool = false;
      let currentHitCount: Int32 = ownerPuppet.GetPS().silentHitCount;
      let autoDetectCount: Int32 = SilentSilencersConfig.AutoDetectionHitCount();
      
      if autoDetectCount > 0 && currentHitCount + 1 >= autoDetectCount {
        shouldDetect = true;
      }

      let chanceToDetect: Float = Cast<Float>(SilentSilencersConfig.BaseDetectionChance() + currentHitCount * SilentSilencersConfig.PerHitDetectionChance()) / 100.0;

      if RandF() <= chanceToDetect {
        shouldDetect = true;
      }

      ownerPuppet.GetPS().silentHitCount += 1;

      // set a timed detection if that option is turned on
      let seconds: Int32 = SilentSilencersConfig.SecondsToDetection();
      if seconds > 0 {
        ownerPuppet.stealthAttackCallback = new StealthAttackDelayCallback();
        ownerPuppet.stealthAttackCallback.npc = ownerPuppet;
        ownerPuppet.stealthAttackCallback.instigator = instigator;
        ownerPuppet.stealthAttackkDelayID = GameInstance.GetDelaySystem(ownerPuppet.GetGame()).DelayCallback(ownerPuppet.stealthAttackCallback, Cast<Float>(seconds), true);
      }

      let distanceSquared: Float = Vector4.DistanceSquared(ownerPuppet.GetWorldPosition(), instigator.GetWorldPosition());
      if !shouldDetect &&
        ((silencedWeapon && distanceSquared >= PowF(SilentSilencersConfig.SilencedGunshotMinDistance(), 2)) || 
        (thrownKnife && distanceSquared >= PowF(SilentSilencersConfig.ThrownKnifeMinDistance(), 2)))
      {
        // this is the block where we are changing behaviour and not alerting the NPC
        let player: ref<GameObject> = GameInstance.GetPlayerSystem(ownerPuppet.GetGame()).GetLocalPlayerMainGameObject();
        if !IsDefined(player) {
          return;
        }

        if SilentSilencersConfig.AfterStealthHitNoKillDebuff() {
          StatusEffectHelper.ApplyStatusEffect(player, t"BaseStatusEffect.SilentSilencerDebuff");
        }
        
        // if SilentSilencersConfig.SoundStimulusRadius() > 0.0001 {
          // let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
          // broadcaster.TriggerSingleBroadcast(player, gamedataStimType.ProjectileDistraction, SilentSilencersConfig.SoundStimulusRadius());
          // SendBroadcastToSquadMembersInRange(ownerPuppet, player, SilentSilencersConfig.SoundStimulusRadius(), gamedataStimType.ProjectileDistraction);
          
          // in 2.0 this triggers combat, and probably isn't needed since they react pretty well now
          // SendBroadcastToSquadMembersInRange(ownerPuppet, player, SilentSilencersConfig.SoundStimulusRadius(), gamedataStimType.SilencedGunshot);
          // SendBroadcastToSquadMembersInRange(ownerPuppet, player, SilentSilencersConfig.SoundStimulusRadius(), gamedataStimType.SoundDistraction);
          
        // }

        // if SilentSilencersConfig.ClosestEnemySearch() {
        //   SendClosestNPCToPlayer(ownerPuppet, player);
        // }
        // LogChannel(n"DEBUG", "not alerting  because of silent");
        return;
      }

      // normal behaviour resumes here, NPC is alerted

      NPCStatesComponent.AlertPuppet(ownerPuppet);
      if IsDefined(evt.attackData.GetSource() as Device) && !IsDefined(evt.attackData.GetWeapon()) {
        return;
      };
      if !TargetTrackingExtension.Get(ownerPuppet, targetTracker) {
        return;
      };
      if SenseComponent.ShouldIgnoreIfPlayerCompanion(ownerPuppet, instigator) {
        return;
      };
      if AIActionHelper.TryChangingAttitudeToHostile(ownerPuppet, instigator) {
        id = targetTracker.GetCurrentPreset();
        TDBID.Append(id, t".droppingCooldownPerHit");
        if instigator.IsPlayer() && instigator.GetTakeOverControlSystem().IsDeviceControlled() {
          instigator = instigator.GetTakeOverControlSystem().GetControlledObject();
          GameObject.ChangeAttitudeToHostile(ownerPuppet, instigator);
        };
        targetTracker.AddDroppingCooldown(instigator, TweakDBInterface.GetFloat(id, 0.00));
        targetTracker.AddThreat(instigator, true, instigator.GetWorldPosition(), 0.00, -1.00, false);
        if instigator.IsSensor() {
          instigator.QueueEvent(new TurnOnVisibilitySenseComponent());
        };
      };

      return;
    }
  }
  wrappedMethod(ownerPuppet, evt);
}

public func SendBroadcastToSquadMembersInRange(npc: wref<ScriptedPuppet>, player: wref<GameObject>, range: Float, stimType: gamedataStimType) -> Void {
  let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
  let squad: ref<SquadMemberBaseComponent> = npc.GetSquadMemberComponent();
  let squadInterface: wref<SquadScriptInterface> = new SquadScriptInterface();
  if squad.GetSquadInterface(squadInterface) {
    let friends: array<wref<Entity>> = squadInterface.ListMembersWeak();
    let distanceSquared: Float = range * range;
    for entity in friends {
      let friend: wref<NPCPuppet> = entity as NPCPuppet;
      if IsDefined(friend) {
        if Vector4.DistanceSquared(friend.GetWorldPosition(), player.GetWorldPosition()) <= distanceSquared {
          broadcaster.SendDrirectStimuliToTarget(player, stimType, friend);
        }
      }
    }
  }
}

public func SendClosestNPCToPlayer(npc: wref<ScriptedPuppet>, player: wref<GameObject>) -> Void {
  let squad: ref<SquadMemberBaseComponent> = npc.GetSquadMemberComponent();
  let squadInterface: wref<SquadScriptInterface> = new SquadScriptInterface();
  if squad.GetSquadInterface(squadInterface) {
    let friends: array<wref<Entity>> = squadInterface.ListMembersWeak();
    let minDistance: Float = 1000000.0;
    let target: wref<NPCPuppet>;
    for entity in friends {
      let friend: wref<NPCPuppet> = entity as NPCPuppet;
      if IsDefined(friend) {
        let distance: Float = Vector4.DistanceSquared(friend.GetWorldPosition(), player.GetWorldPosition());
        if distance < minDistance {
          minDistance = distance;
          target = friend;
        }
      }
    }
    if IsDefined(target) {
      let broadcaster: ref<StimBroadcasterComponent> = player.GetStimBroadcasterComponent();
      let investigateData: stimInvestigateData;
      let delay: Float = RandF() * 2.0;
      broadcaster.SendDrirectStimuliToTarget(player, gamedataStimType.CombatWhistle, target, investigateData, delay);
    }
  }
}

// public func SendSquadMembersWithinRangeToPlayer(npc: wref<ScriptedPuppet>) -> Void {
//   let squad: ref<SquadMemberBaseComponent> = npc.GetSquadMemberComponent();
//   let squadInterface: wref<SquadScriptInterface> = new SquadScriptInterface();
//   if squad.GetSquadInterface(squadInterface) {
//     let friends: array<wref<Entity>> = squadInterface.ListMembersWeak();
//     for entity in friends {
//       let friend: wref<NPCPuppet> = entity as NPCPuppet;
//       if IsDefined(friend) && friend != npc {
//         if Vector4.DistanceSquared(npc.GetWorldPosition(), friend.GetWorldPosition()) <= PowF(SilentSilencersConfig.SquadSearchingRadius(), 2) {
//           SendNPCToPlayer(friend, SilentSilencersConfig.SearchAccuracy());
//         }
//       }
//     }
//   }
// }

// public func SendNPCToPlayer(npc: wref<ScriptedPuppet>, accuracy: Float) -> Void {
//   let end: AIPositionSpec;
//   let endWorldPosition: WorldPosition;
//   let moveCommand: ref<AIMoveToCommand>;
//   let targetPosition: Vector4;
//   let AIcomponent: ref<AIHumanComponent> = npc.GetAIControllerComponent();
//   let player: ref<GameObject> = GameInstance.GetPlayerSystem(npc.GetGame()).GetLocalPlayerMainGameObject();
  
//   if Equals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Alerted) || 
//   Equals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Relaxed) {
//     // accuracy
//     let distance: Float = Vector4.Distance(npc.GetWorldPosition(), player.GetWorldPosition());
//     let radius: Float = (1.0 - accuracy) * distance;
//     targetPosition = player.GetWorldPosition() + RandCircle(radius);

//     let distanceFromV: Float = Vector4.Distance(targetPosition, player.GetWorldPosition());
//     LogChannel(n"DEBUG", s"sending NPC to \(targetPosition), distance from V: \(distanceFromV)");
    
//     WorldPosition.SetVector4(endWorldPosition, targetPosition);
//     AIPositionSpec.SetWorldPosition(end, endWorldPosition);
//     moveCommand = new AIMoveToCommand();
//     moveCommand.movementTarget = end;
//     moveCommand.facingTarget = end;
//     moveCommand.ignoreNavigation = false;
//     moveCommand.desiredDistanceFromTarget = 2.00;
//     moveCommand.movementType = moveMovementType.Run;
//     moveCommand.finishWhenDestinationReached = true;
//     moveCommand.removeAfterCombat = true;
//     AIcomponent.SendCommand(moveCommand);

//     // let policy = new MovePolicies();
//     // policy.SetDestinationPosition(targetPosition);
//     // policy.SetMovementType(moveMovementType.Sprint);
//     // policy.SetIgnoreNavigation(false);
//     // policy.SetAvoidObstacleWithinTolerance(true);
//     // policy.SetStopOnObstacle(true);
//     // npc.GetMovePolicesComponent().AddPolicies(policy);
//   }
// }

public func RandCircle(radius: Float) -> Vector4 {
  let r: Float = radius * SqrtF(RandRangeF(0, 1));
  let angle: Float = RandRangeF(0.00, 6.2832);
  return Vector4(r * CosF(angle), r * SinF(angle), 0.00, 1.00);
}

@addMethod(ReactionManagerComponent)
private func ShouldStimNotBeProcessedForSilencedShots(stimEvent: ref<StimuliEvent>) -> Bool {
  return (Equals(stimEvent.stimType, gamedataStimType.Bullet) && Equals(stimEvent.stimPropagation, gamedataStimPropagation.Audio)) ||
  (Equals(stimEvent.stimType, gamedataStimType.SilencedGunshot) && Equals(stimEvent.stimPropagation, gamedataStimPropagation.Audio));
}

@wrapMethod(ReactionManagerComponent)
private final func ShouldStimBeProcessed(stimEvent: ref<StimuliEvent>, delayed: Bool) -> Bool {
  // LogChannel(n"DEBUG", s"ShouldStimBeProcessed: \(stimEvent.stimType), \(stimEvent.stimPropagation)");
  let player: ref<PlayerPuppet> = stimEvent.sourceObject as PlayerPuppet;
  if IsDefined(player) && this.ShouldStimNotBeProcessedForSilencedShots(stimEvent) {
    let playerData: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
    if !IsDefined(playerData) {
      return wrappedMethod(stimEvent, delayed);
    }

    let rightWeapon: ref<WeaponObject> = playerData.GetActiveWeaponObject(gamedataEquipmentArea.Weapon) as WeaponObject;
    let isSilenced: Bool = this.IsWeaponSilencedForStims(player, rightWeapon, playerData.GetLastUsedWeaponItemID());

    // when dual wielding both weapons fire together, so the shot is only silent if both weapons are
    let leftWeaponID: ItemID = playerData.GetActiveItem(gamedataEquipmentArea.Weapon, true);
    if isSilenced && ItemID.IsValid(leftWeaponID) {
      let leftWeapon: ref<WeaponObject> = GameInstance.GetTransactionSystem(player.GetGame()).GetItemInSlotByItemID(player, leftWeaponID) as WeaponObject;
      if IsDefined(leftWeapon) {
        isSilenced = this.IsWeaponSilencedForStims(player, leftWeapon, leftWeaponID);
      }
    }

    if isSilenced {
      return false;
    }
  }

  return wrappedMethod(stimEvent, delayed);
}

@addMethod(ReactionManagerComponent)
private func IsWeaponSilencedForStims(player: ref<PlayerPuppet>, weapon: ref<WeaponObject>, recordItemID: ItemID) -> Bool {
  if IsDefined(weapon) {
    if weapon.IsSilenced() {
      // LogChannel(n"DEBUG", "ShouldStimBeProcessed() aborting due to silenced weapon");
      return true;
    }

    let canStealthHit: Bool = GameInstance.GetStatsSystem(player.GetGame()).GetStatValue(Cast<StatsObjectID>(weapon.GetEntityID()), gamedataStatType.CanSilentKill) > 0.00;
    if canStealthHit {
      // LogChannel(n"DEBUG", "ShouldStimBeProcessed() aborting due to silenced weapon (gamedataStatType.CanSilentKill)");
      return true;
    }
  }

  // some weapons are silent through their record but don't send silenced gunshot stims
  let weaponRecord: ref<WeaponItem_Record> = TweakDBInterface.GetWeaponItemRecord(ItemID.GetTDBID(recordItemID));
  if IsDefined(weaponRecord) {
    let statModifiers: array<wref<StatModifier_Record>>;
    weaponRecord.StatModifiers(statModifiers);
    for modifier in statModifiers {
      let constantModifier: ref<ConstantStatModifier_Record> = modifier as ConstantStatModifier_Record;
      if IsDefined(constantModifier) {
        if Equals(constantModifier.StatType().StatType(), gamedataStatType.CanSilentKill) && Equals(constantModifier.ModifierType(), n"Additive") && constantModifier.Value() > 0.0 {
          // LogChannel(n"DEBUG", "ReactionManagerComponent.ShouldStimBeProcessed() aborting due to silenced weapon in weapon record (gamedataStatType.CanSilentKill)");
          return true;
        }
      }
    }
  }
  return false;
}

public class StealthAttackDelayCallback extends DelayCallback {
  public let instigator: wref<GameObject>;
  public let npc: wref<ScriptedPuppet>;

  public func Call() -> Void {
    // start combat if NPC is alive and not in combat
    if !ScriptedPuppet.IsActive(this.npc) || !ScriptedPuppet.IsActive(this.instigator) || NPCPuppet.IsInCombat(this.npc) {
      return;
    }

    // basically copy of normal process
    NPCStatesComponent.AlertPuppet(this.npc);
    let targetTracker: wref<TargetTrackingExtension>;
    if !TargetTrackingExtension.Get(this.npc, targetTracker) {
      return;
    }
    if SenseComponent.ShouldIgnoreIfPlayerCompanion(this.npc, this.instigator) {
      return;
    }
    if AIActionHelper.TryChangingAttitudeToHostile(this.npc, this.instigator) {
      let id: TweakDBID = targetTracker.GetCurrentPreset();
      TDBID.Append(id, t".droppingCooldownPerHit");
      if this.instigator.IsPlayer() && this.instigator.GetTakeOverControlSystem().IsDeviceControlled() {
        this.instigator = this.instigator.GetTakeOverControlSystem().GetControlledObject();
        GameObject.ChangeAttitudeToHostile(this.npc, this.instigator);
      };
      targetTracker.AddDroppingCooldown(this.instigator, TweakDBInterface.GetFloat(id, 0.00));
      targetTracker.AddThreat(this.instigator, true, this.instigator.GetWorldPosition(), 0.00, -1.00, false);
      if this.instigator.IsSensor() {
        this.instigator.QueueEvent(new TurnOnVisibilitySenseComponent());
      }
    }
  }
}

@addField(ScriptedPuppet)
public let stealthAttackkDelayID: DelayID;

@addField(ScriptedPuppet)
public let stealthAttackCallback: ref<StealthAttackDelayCallback>;

// @wrapMethod(SenseComponent)
// public final func RefreshCombatDetectionMultiplier(target: ref<ScriptedPuppet>) -> Void {
//   wrappedMethod(target);
  
//   if StatusEffectHelper.HasStatusEffectWithTagConst(target, n"SilentSilencersDebuff") {
//     LogChannel(n"DEBUG", s"SilentSilencersDebuff: \(this.GetDetectionMultiplier(target.GetEntityID())) -> \(this.GetDetectionMultiplier(target.GetEntityID()) * 1.5)");
//     // this.SetDetectionMultiplier(target.GetEntityID(), this.GetDetectionMultiplier(target.GetEntityID()) * 1.5);
//   }
// }

@addField(PlayerPuppet)
private let m_coverVisibilityBlockedSilentSilencers: Bool;

@replaceMethod(PlayerPuppet)
public final func UpdateVisibility() -> Void {
  let shouldUseCombatVisibility: Bool = false;
  let shouldCoverModiferBeActive: Bool = this.m_behindCover && !this.m_coverVisibilityPerkBlocked && !this.m_inCombat && !this.m_coverVisibilityBlockedSilentSilencers; // added condition here
  shouldUseCombatVisibility = this.m_coverVisibilityPerkBlocked || this.m_inCombat || this.m_coverVisibilityBlockedSilentSilencers; // added condition here
  this.EnableCombatVisibilityDistances(shouldUseCombatVisibility);
  if shouldCoverModiferBeActive && !this.m_coverModifierActive {
    this.m_coverModifierActive = GameInstance.GetStatsSystem(this.GetGame()).ApplyModifierGroup(Cast<StatsObjectID>(this.GetEntityID()), TDBID.ToNumber(this.m_coverRecordID));
  } else {
    if !shouldCoverModiferBeActive && this.m_coverModifierActive {
      GameInstance.GetStatsSystem(this.GetGame()).RemoveModifierGroup(Cast<StatsObjectID>(this.GetEntityID()), TDBID.ToNumber(this.m_coverRecordID));
      this.m_coverModifierActive = false;
    };
  };
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  wrappedMethod();
  this.m_coverVisibilityBlockedSilentSilencers = false;
}

@wrapMethod(PlayerPuppet)
protected cb func OnStatusEffectApplied(evt: ref<ApplyStatusEffectEvent>) -> Bool {
  wrappedMethod(evt);

  if evt.staticData.GetID() == t"BaseStatusEffect.SilentSilencerDebuff" {
    this.m_coverVisibilityBlockedSilentSilencers = true;
    this.UpdateVisibility();
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnStatusEffectRemoved(evt: ref<RemoveStatusEffect>) -> Bool {
  wrappedMethod(evt);

  if evt.staticData.GetID() == t"BaseStatusEffect.SilentSilencerDebuff" {
    this.m_coverVisibilityBlockedSilentSilencers = false;
    this.UpdateVisibility();
  }
}
