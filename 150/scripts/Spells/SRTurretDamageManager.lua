-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships SRTurretDamageManager with its preload table only (turretdamagemarker). It is the Rift lane
-- turrets' own damage ramp on champions; the other maps' turrets keep TurretDamageManager, whose blocks (1.0.0.132) this script repeats.
-- V3.5: "Turrets now deal 105% damage to champions for the first attack, increased from 94.5%" and "25% additional damage for consecutive attacks on
-- the same champion (max 225%), increased from 20%". Riot's 3.12.0.258 replays: 1.05, 1.3125, 1.575, 1.8375, 2.1, 2.3625 times the turret's attack
-- damage after armor. The 1.05 is the map's own turret-to-champion ratio (LEVELS/Map1/Constants.var), so this script's part is 1 + 0.25 a stack
-- (132: 0.9 + 0.2), with the 132 script's two counters: three stacks on the turret, then two on the target (132: three), as the client's item 1502
-- says: "[client text]", then "25% additional damage. (Max 50% bonus damage)".
NonDispellable = true
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetBuffCountFromCaster, Params = { DestVar = "TurretBuffCount", TargetVar = "Owner", CasterVar = "Owner", BuffName = "TurretDamageMarker" } },
    { Function = BBGetBuffCountFromCaster, Params = { DestVar = "TargetBuffCount", TargetVar = "Target", CasterVar = "Owner", BuffName = "TurretDamageMarker" } },
    { Function = BBMath, Params = { Src1Var = "TurretBuffCount", Src1Value = 0, Src2Var = "TargetBuffCount", Src2Value = 0, DestVar = "BuffCount", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Value = 0.25, Src2Var = "BuffCount", Src2Value = 0, DestVar = "DamageBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Value = 1, Src2Var = "DamageBonus", Src2Value = 0, DestVar = "DamageBonus", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "DamageBonus", Src1Value = 0, Src2Var = "DamageAmount", Src2Value = 0, DestVar = "DamageAmount", MathOp = MO_MULTIPLY } },
    { Function = BBIf, Params = { Src1Var = "TurretBuffCount", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "TurretDamageMarker", BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 2, NumberOfStacks = 1, Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
    } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TurretDamageMarker", BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 3, NumberOfStacks = 1, Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "turretdamagemarker" } },
}
