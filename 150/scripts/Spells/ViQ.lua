-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault Breaker (Q), 3.12.0.258, a charged spell like VarusQ: the press starts
-- the charge, letting the key go dashes toward the aim the client sent. The damage goes from Effect1 (+ Coefficient x bonus attack damage)
-- to Effect2 (+ twice that) over ChannelDuration; that it grows evenly is not proven. The dash grows in five steps, one per quarter second,
-- from CastRange to CastRangeGrowthMax: Riot = the 3.11 and 3.12 replays (6 games with Vi). 353 dashes, all of six lengths (about 250, 343,
-- 436, 529, 622 and 715), at 1450, 1515, 1465, 1455, 1483 and 1537. While she charges she is 15 percent slower (ViQLaunch) and does not
-- attack or use her other abilities (the server refuses them: SpellSystem.HoldsCharge); the right to attack is back when the dash starts
-- (Riot); a charge not let go fails 4.5 s after the press, with Vi_Q_Expire twice, and keeps its whole cooldown (Riot). One that a stun, a
-- silence or a taunt cuts leaves 3 s of cooldown (Riot: SetCooldown 3.00, 0.33 and 0.46 s after it) and gives half the mana back (patch
-- notes, V3.03).
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargePosition", DestVarTable = "CharVars", SrcVar = "TargetPos" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "NextBuffVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "FirstPass", DestVarTable = "NextBuffVars", SrcVar = "ViPass", SrcVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "Level" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQLaunchSound",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQLaunch",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQ",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQVFX",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Start", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "FirstPass", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Level", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Cut", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell1_Run", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Spell1_Idle", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OverrideAnim = "Spell1_Idle", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle3", OverrideAnim = "Spell1_Idle", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle4", OverrideAnim = "Spell1_Idle", OwnerVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Held", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "ChargeReleased", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
      { Function = BBSetVarInTable, Params = { DestVar = "ChargeReleased", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "Level", SrcVarTable = "InstanceVars" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Full", DataField = "ChannelDuration", SpellName = "ViQ" } },
      { Function = BBMath, Params = { Src1Var = "Held", Src1Value = 0, Src2Var = "Full", Src2Value = 0, DestVar = "Charge",
          MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Charge", Src1Value = 0, Src2Value = 1, DestVar = "Charge", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "Charge", Src1Value = 0, Src2Value = 0, DestVar = "Charge", MathOp = MO_MAX } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Low", Effect = 1, SpellName = "ViQ", LevelVar = "Level" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "High", Effect = 2, SpellName = "ViQ", LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "High", Src1Value = 0, Src2Var = "Low", Src2Value = 0, DestVar = "Gap",
          MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Var = "Charge", Src2Value = 0, DestVar = "Gap",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Low", Src1Value = 0, Src2Var = "Gap", Src2Value = 0, DestVar = "Damage", MathOp = MO_ADD } },
      { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1, SpellName = "ViQ" } },
      { Function = BBMath, Params = { Src1Var = "Charge", Src1Value = 0, Src2Value = 1, DestVar = "Growth", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Ratio", Src1Value = 0, Src2Var = "Growth", Src2Value = 0, DestVar = "Ratio",
          MathOp = MO_MULTIPLY } },
      { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "BonusAD" } },
      { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, DestVar = "Extra",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "ViQDamage",
          DestVarTable = "CharVars", MathOp = MO_ADD } },
      -- A step is one of her own quarter second passes since the key was pressed (569 charges in the 3.11 to 3.13 replays: none within 0.16 s, one
      -- between 0.13 and 0.51 s, two between 0.34 and 0.77, three between 0.59 and 1.01, four between 0.81 and 1.26).
      { Function = BBMath, Params = { Src1Var = "ViPass", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "FirstPass",
          Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Steps", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 5, DestVar = "Steps", MathOp = MO_MIN } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange", SpellName = "ViQ" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Far", DataField = "CastRangeGrowthMax", SpellName = "ViQ" } },
      { Function = BBMath, Params = { Src1Var = "Far", Src1Value = 0, Src2Var = "Reach", Src2Value = 0, DestVar = "Grow",
          MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Grow", Src1Value = 0, Src2Var = "Steps", Src2Value = 0, DestVar = "Grow",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Grow", Src1Value = 0, Src2Value = 5, DestVar = "Grow", MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Reach", Src1Value = 0, Src2Var = "Grow", Src2Value = 0, DestVar = "Reach",
          MathOp = MO_ADD } },
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1450 } },
      { Function = BBIf, Params = { Src1Var = "Steps", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1515 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Steps", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1465 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Steps", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1455 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Steps", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1483 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Steps", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1537 } },
      } },
      { Function = BBSetVarInTable, Params = { DestVar = "Aim", SrcVar = "ChargePosition", SrcVarTable = "CharVars" } },
      { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "Aim" } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
          Lock = false } },
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
          PositionVar = "EndPos" } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQLaunch", ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQVFX", ResetDuration = 0 } },
      -- ViQMissile flies further than she does, 300 and 95 more a step (465 of 465 in the 3.11 to 3.13 replays).
      { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 95, DestVar = "Flight", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Flight", Src1Value = 0, Src2Value = 300, DestVar = "Flight", MathOp = MO_ADD } },
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Flight", OffsetAngle = 0,
          PositionVar = "FlightEnd" } },
      -- ViQMissile leaves from her feet and stays on the ground (458 of 458 in the 3.11 to 3.13 replays), as a cast from her own position does.
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "FlightEnd", EndPosVar = "FlightEnd",
          OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
          OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
          UpdateAutoAttackTimer = false } },
      { Function = BBEndChargeCast150, Params = { OwnerVar = "Owner", SlotNumber = 0, AimVar = "Aim" } },
      { Function = BBSetVarInTable, Params = { DestVar = "EndPos", DestVarTable = "NextBuffVars", SrcVar = "EndPos" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcVar = "Speed" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Reach", DestVarTable = "NextBuffVars", SrcVar = "Reach" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQDash",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "CanCast", Status = GetCanCast } },
      { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "Taunted", Status = GetTaunted } },
      { Function = BBIf, Params = { Src1Var = "CanCast", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Cut", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Taunted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Cut", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Held", Value2 = 4.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargeReleased", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQVFX", ResetDuration = 0 } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQLaunch", ResetDuration = 0 } },
  { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Spell1", Blend = true } },
  { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run", OwnerVar = "Owner" } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run2", OwnerVar = "Owner" } },
  } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle3", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle4", OwnerVar = "Owner" } },
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBEndChargeCast150, Params = { OwnerVar = "Owner", SlotNumber = 0, Failed = true } },
      { Function = BBIf, Params = { Src1Var = "Cut", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 0, Src = 3, BroadcastEvent = false } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Price", DataField = "ManaCost", SpellName = "ViQ", DataFieldByLevel = true,
            LevelVar = "Level", LevelVarTable = "InstanceVars" } },
        { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Value = 0.5, DestVar = "Price", MathOp = MO_MULTIPLY } },
        { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Price" } },
      } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Expire.troy", BindObjectVar = "Owner", BoneName = "L_HAND",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Expire.troy", BindObjectVar = "Owner", BoneName = "L_HAND",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_end", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = false } },
  } },
}
