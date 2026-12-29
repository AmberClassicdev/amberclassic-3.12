-- NOT RETAIL. PoppyHeroicCharge (1.0.0.132 script, Heroic Charge) as V3.8 rewrote it ("Spell has been refactored to better detect terrain"). Measured on 13
-- casts of a 3.11 replay (no 3.12 replay has Poppy, and no note changes the spell between V3.10 and V3.12): she reaches her target at 1600 whatever her
-- movement speed (her path starts 0.05 s ahead), then PoppyEPushEnemy (Knockback, 2 s, shown) and Poppy leave at 1400.
-- The ground is tried every 50 units beyond the target: 8 pushes stopped after 0, 50, 150, 150, 200, 250, 250 and 350 units, and stunned there. The 4 pushes
-- that met nothing carried the target 315, 329, 344 and 362 units, Poppy ending 75 behind it. Read from that, not stated by any source: the ground is tried
-- up to 400 and a free push is 350.
-- Her run is Spell1 while she charges (13 of 13).
-- Her own buff of the charge is never announced (13 casts): an internal buff.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { DurationVar = "Duration" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "SlashSpeed", MathOp = "MO_ADD" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "SlashSpeed", SrcValue = 1600 } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Riot150PathLead = 0.05 } },
  { Global = "OnBuffActivateBuildingBlocks", Append = { { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell1", OwnerVar = "Owner" } }, } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = { { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } }, } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBIfNotHasBuff", Where = { BuffName = "PoppyHeroicChargePart2" }, Count = 1, Set = { BuffName = "PoppyEPushSelf" } },
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBGetPointByUnitFacingOffset", Count = 1, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "PoppyPos" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Caster", PositionVar = "VictimPos" } },
    { Function = BBDistanceBetweenPoints, Params = { DestVar = "Gap", Point1Var = "PoppyPos", Point2Var = "VictimPos" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Travel", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Scanning", SrcValue = 1 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Blocked", DestVarTable = "NextBuffVars", SrcValue = false } },
    { Function = BBWhile, Params = { Src1Var = "Scanning", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Travel", Src1Value = 0, Src2Value = 50, DestVar = "Next", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src2Var = "Next", Src1Value = 0, Src2Value = 0, DestVar = "Reach", MathOp = MO_ADD } },
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0, PositionVar = "StepPos" } },
      { Function = BBIsPathable, Params = { DestPosVar = "StepPos", ResultVar = "Open" } },
      { Function = BBIf, Params = { Src1Var = "Open", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Travel", SrcVar = "Next" } },
        { Function = BBIf, Params = { Src1Var = "Travel", Value2 = 400, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Scanning", SrcValue = 0 } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Blocked", DestVarTable = "NextBuffVars", SrcValue = true } },
        { Function = BBSetVarInTable, Params = { DestVar = "Scanning", SrcValue = 0 } },
      } },
    } },
    { Function = BBMath, Params = { Src1Var = "Travel", Src1Value = 0, Src2Value = 350, DestVar = "Travel", MathOp = MO_MIN } },
    { Function = BBMath, Params = { Src1Var = "Gap", Src2Var = "Travel", Src1Value = 0, Src2Value = 0, DestVar = "VictimEnd", MathOp = MO_ADD } },
    { Function = BBSetVarInTable, Params = { DestVar = "PoppyEnd", SrcVar = "VictimEnd" } },
    { Function = BBIf, Params = { Src1Var = "Blocked", Src1VarTable = "NextBuffVars", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "VictimEnd", Src1Value = 0, Src2Value = 75, DestVar = "PoppyEnd", MathOp = MO_SUBTRACT } },
    } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "PoppyEnd", OffsetAngle = 0, PositionVar = "SelfTargetPos",
        PositionVarTable = "NextBuffVars" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "VictimEnd", OffsetAngle = 0, PositionVar = "NewTargetPos" } },
  } },
  -- The clash looks at the unit she carries (12 of 12).
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "HeroicCharge_tar.troy" }, Set = { TargetObjectVar = "Caster" } },
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "PoppyHeroicChargePart2", TargetVar = "Caster" }, Count = 1,
    Set = { BuffName = "PoppyEPushEnemy", BuffType = BUFF_Knockback, IsHiddenOnClient = false } },
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBIfHasBuff", Where = { BuffName = "PoppyHeroicChargePart2" }, Count = 1, Set = { BuffName = "PoppyEPushEnemy" } },
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "PoppyHeroicChargePart2", TargetVar = "Owner" }, Count = 1, Set = { BuffName = "PoppyEPushSelf" } },
}
