-- NOT RETAIL: written for Amberline (150/scripts/README.md). Elastic Slingshot (E), 3.12.0.258, a charged spell like VarusQ. Riot = the
-- 3.11 and 3.12 replays (3 games with Zac). The reach grows evenly from CastRange to CastRangeGrowthMax over CastRangeGrowthDuration (Riot
-- sends the slot's new reach about ten times a second; this server does not, the client has the same three numbers). Letting go leaps to
-- the aim, at most that far. Zac does not move meanwhile; another order, a silence or a stun, or 4.5 s without letting go end the charge
-- with half of the price back and half of the cooldown (tooltip; Riot: 24 of 158 charges end without a leap, the longest after 4.58 s).
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = true } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ZacR" }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.04, DestVar = "Price", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Value = 0.5, DestVar = "Back", DestVarTable = "NextBuffVars",
      MathOp = MO_MULTIPLY } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = -0.04, DestVar = "Price", MathOp = MO_MULTIPLY } },
  { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Price" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargeOrdered", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargePosition", DestVarTable = "CharVars", SrcVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "NextBuffVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "Level" } },
  { Function = BBStopMove, Params = { TargetVar = "Owner" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 4.5, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Start", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Level", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Back", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Spell3_windup", OwnerVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Held", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "ChargeReleased", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Least", DataField = "CastRange", SpellName = "ZacE" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Most", DataField = "CastRangeGrowthMax", SpellName = "ZacE",
          DataFieldByLevel = true, LevelVar = "Level", LevelVarTable = "InstanceVars" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Full", DataField = "CastRangeGrowthDuration", SpellName = "ZacE",
          DataFieldByLevel = true, LevelVar = "Level", LevelVarTable = "InstanceVars" } },
      { Function = BBMath, Params = { Src1Var = "Held", Src1Value = 0, Src2Var = "Full", Src2Value = 0, DestVar = "Part",
          MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 1, DestVar = "Part", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0, DestVar = "Part", MathOp = MO_MAX } },
      { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Var = "Least", Src2Value = 0, DestVar = "Reach",
          MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Reach", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Reach",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Reach", Src1Value = 0, Src2Var = "Least", Src2Value = 0, DestVar = "Reach",
          MathOp = MO_ADD } },
      { Function = BBSetVarInTable, Params = { DestVar = "Aim", SrcVar = "ChargePosition", SrcVarTable = "CharVars" } },
      { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "Aim" } },
      { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Aim", DestVar = "Distance" } },
      { Function = BBIf, Params = { Src1Var = "Distance", Src2Var = "Reach", CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
            PositionVar = "Aim" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcVar = "Reach" } },
      } },
      { Function = BBEndChargeCast150, Params = { OwnerVar = "Owner", SlotNumber = 2, AimVar = "Aim" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Aim", DestVarTable = "InstanceVars", SrcVar = "Aim" } },
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "CanCast", Status = GetCanCast } },
      { Function = BBIf, Params = { Src1Var = "CanCast", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBIf, Params = { Src1Var = "ChargeOrdered", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Held", Value2 = 4.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargeReleased", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargeOrdered", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Aim", DestVarTable = "NextBuffVars", SrcVar = "Aim", SrcVarTable = "InstanceVars" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacEMove",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBEndChargeCast150, Params = { OwnerVar = "Owner", SlotNumber = 2, Failed = true } },
      { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Back",
          DeltaVarTable = "InstanceVars" } },
      { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
          DestVar = "Held", MathOp = MO_SUBTRACT } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Cool", DataField = "Cooldown", SpellName = "ZacE", DataFieldByLevel = true,
          LevelVar = "Level", LevelVarTable = "InstanceVars" } },
      { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
      { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Cool",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Value = 0.5, DestVar = "Cool", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Var = "Held", Src2Value = 0, DestVar = "Cool",
          MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Value = 0, DestVar = "Cool", MathOp = MO_MAX } },
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, SlotNumber = 2, Src = 0, SrcVar = "Cool", BroadcastEvent = false } },
    } },
  } },
}
