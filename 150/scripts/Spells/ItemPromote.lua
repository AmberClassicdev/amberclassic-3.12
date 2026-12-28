-- NOT RETAIL. Banner of Command. Client text of 3.12: "[client text]" No source gives what the unit gains in 3.12: the values are those of the
-- 1.0.0.132 summoner spell Promote, whose name, icon and effects the 3.12 stub keeps. The reach, 1000, is the record's.
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "bloodboil_buf.troy"
AutoBuffActivateAttachBoneName = "l_hand"
AutoBuffActivateEffect2 = "bloodboil_buf.troy"
AutoBuffActivateAttachBoneName2 = "r_hand"
PersistsThroughDeath = true
NonDispellable = true
CanCastBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
  { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1000,
      Flags = "AffectFriends AffectMinions NotAffectSelf ", IteratorVar = "Unit", MaximumUnitsToPick = 10,
      BuffNameFilter = "PromoteMeBuff", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", BuffName = "ItemPromote" }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", BuffName = "SummonerPromoteSR" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
        } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = true } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemPromote", Src = 180 } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 100, DestVar = "BonusHealth",
      DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "BonusHealth", Src1VarTable = "NextBuffVars", Src1Value = 0, Src2Value = 100,
      DestVar = "BonusHealth", DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 5, DestVar = "BonusArmor", DestVarTable = "NextBuffVars",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "BonusArmor", Src1VarTable = "NextBuffVars", Src1Value = 0, Src2Value = 20,
      DestVar = "BonusArmor", DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 0.75, DestVar = "TotalMR", DestVarTable = "NextBuffVars",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "TotalMR", Src1VarTable = "NextBuffVars", Src1Value = 0, Src2Value = 10, DestVar = "TotalMR",
      DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
  { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1000,
      Flags = "AffectFriends AffectMinions NotAffectSelf ", IteratorVar = "Unit", MaximumUnitsToPick = 10,
      BuffNameFilter = "PromoteMeBuff", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", BuffName = "ItemPromote" }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", BuffName = "SummonerPromoteSR" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ItemPromote",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "BonusHealth", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "BonusArmor", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "TotalMR", RequiredVarTable = "InstanceVars" } },
  { Function = BBRedirectGold, Params = { RedirectSourceVar = "Owner", RedirectTargetVar = "Attacker" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Summoner_Flash.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Summoner_Cast.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.5 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatAttackRangeMod, TargetVar = "Owner", Delta = 75 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatSpellBlockMod, TargetVar = "Owner", Delta = 0, DeltaVar = "TotalMR",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "BonusArmor",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncScaleSkinCoef, Params = { OwnerVar = "Owner", Scale = 0.4 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Healed", DestVarTable = "InstanceVars", SrcValue = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", Delta = 0, DeltaVar = "BonusHealth",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncScaleSkinCoef, Params = { OwnerVar = "Owner", Scale = 0.4 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 5, TrackTimeVar = "LastTaunt", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 850,
        Flags = "AffectEnemies AffectTurrets ", IteratorVar = "Unit", MaximumUnitsToPick = 1, InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBApplyTaunt, Params = { AttackerVar = "Unit", TargetVar = "Owner", Duration = 10 } },
    } },
  } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "GemKnightBasicAttack_tar.troy", BindObjectVar = "Target",
      TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
