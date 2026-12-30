-- NOT RETAIL: written for Amberline (150/scripts/README.md). The Culling (R), 3.12.0.258. For Effect1 s he fires one shot every 1 /
-- (Effect4 + Effect3 x attacks per second) s, the first one after that time, floor(Effect1 x rate) of them (their number is the tooltip's
-- f2, 17 in a 3.12 game with 17 missiles; the wiki has 13, 15 and 17 at least; the formula is RiotZed's for 4.17, whose record has the same
-- effects), with the attack speed he had at the cast. LucianRMissile and LucianRMissileOffhand in turn; Riot starts with either (12 and 16
-- of the 3.12 Cullings) by a rule that is not known: chance here. All shots keep the direction of the cast while he walks. He cannot
-- attack, Q and W are refused, E is not. It ends with the last shot, with a second cast (LucianRDisable), or with a control that stops
-- attacks (wiki); then the cooldown starts and Lightslinger is armed (Riot).
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LucianRFrom", PositionVarTable = "CharVars" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1400, OffsetAngle = 0, PositionVar = "LucianRTo",
      PositionVarTable = "CharVars" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SpellSlotValue = 3,
      SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Level", RequiredVarTable = "InstanceVars" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell3", OverrideAnim = "Spell3_ULT", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell4", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Spell4_Idle", OwnerVar = "Owner" } },
  { Function = BBSetSpell, Params = { SlotNumber = 3, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "LucianRDisable",
      TargetVar = "Owner" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 3, Src = 0.75, BroadcastEvent = false, ReadyVoice312 = false } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBGetAttacksPerSecond312, Params = { TargetVar = "Owner", DestVar = "Rate" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Fast", Effect = 3, SpellName = "LucianR", LevelVar = "Level",
      LevelVarTable = "InstanceVars" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Slow", Effect = 4, SpellName = "LucianR", LevelVar = "Level",
      LevelVarTable = "InstanceVars" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 1, SpellName = "LucianR", LevelVar = "Level",
      LevelVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Fast", Src2Value = 0, DestVar = "Rate", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Slow", Src2Value = 0, DestVar = "Rate", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Time", Src2Value = 0, DestVar = "Left",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Left",
      DestVarTable = "InstanceVars", MathOp = MO_ROUNDDOWN } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Rate", Src2Value = 0, DestVar = "Wait", DestVarTable = "InstanceVars",
      MathOp = MO_DIVIDE } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Wait", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Next", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "Off", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 100, InnerRadius = 100, ResultVar = "Chance" } },
  { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "Chance", OutputAngleVar = "Roll" } },
  { Function = BBIf, Params = { Src1Var = "Roll", Value2 = 0, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Off", DestVarTable = "InstanceVars", SrcValue = 1 } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "Next", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Next", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Wait",
          Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Next", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Left", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Left",
          DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
      { Function = BBIf, Params = { Src1Var = "Off", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
            SpellName = "LucianRMissile", TargetVar = "Owner" } },
        { Function = BBOffsetPosition312, Params = { PosVar = "Here", FromVar = "LucianRFrom", FromVarTable = "CharVars",
            ToVar = "LucianRTo", ToVarTable = "CharVars", Along = 30, Side = 45, Raise = 200, ResultVar = "Start" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Off", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
            SpellName = "LucianRMissileOffhand", TargetVar = "Owner" } },
        { Function = BBOffsetPosition312, Params = { PosVar = "Here", FromVar = "LucianRFrom", FromVarTable = "CharVars",
            ToVar = "LucianRTo", ToVarTable = "CharVars", Along = 30, Side = -25, Raise = 200, ResultVar = "Start" } },
      } },
      { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Off", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Off",
          DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
      { Function = BBOffsetPosition312, Params = { PosVar = "Start", FromVar = "LucianRFrom", FromVarTable = "CharVars",
          ToVar = "LucianRTo", ToVarTable = "CharVars", Along = 1400, Side = 0, ResultVar = "End" } },
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "End", EndPosVar = "End",
          OverrideCastPosition = true, OverrideCastPosVar = "Start", SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0,
          OverrideForceLevelVar = "Level", OverrideForceLevelVarTable = "InstanceVars", OverrideCoolDownCheck = true,
          FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
      { Function = BBIf, Params = { Src1Var = "Left", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
    } },
  } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = true } },
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Suppression, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Polymorph, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockup, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockback, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
    } },
  } },
}
-- Relentless Pursuit is ready again when a champion dies by him or with his help while he fires (tooltip; wiki).
BuffOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 2, Src = 0, BroadcastEvent = false } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_R_refresh.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
}
BuffOnAssistBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 2, Src = 0, BroadcastEvent = false } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_R_refresh.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell3", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetSpell, Params = { SlotNumber = 3, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "LucianR",
      TargetVar = "Owner" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Cool", DataField = "Cooldown", SpellName = "LucianR", DataFieldByLevel = true,
      LevelVar = "Level", LevelVarTable = "InstanceVars" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Cool",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 3, Src = 0, SrcVar = "Cool", BroadcastEvent = false, ReadyVoice312 = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Armed" } },
    { Function = BBMath, Params = { Src1Var = "Armed", Src1Value = 0, Src2Value = 4.5, DestVar = "LucianSoundAt",
        DestVarTable = "CharVars", MathOp = MO_ADD } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassiveBuff",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
