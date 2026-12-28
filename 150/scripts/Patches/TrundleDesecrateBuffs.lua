-- NOT RETAIL. TrundleDesecrateBuffs (1.0.0.132 script: Contaminate) as Frozen Domain (patch notes V3.6): no tenacity any more, 8/11/14/17/20% more healing from all
-- sources (3.12 tooltip; TrundleDesecrate gives HealingBonus).
-- The buff takes the healing bonus where the old one took the tenacity.
Patches = {
  { Global = "BuffOnAllowAddBuildingBlocks", Value = {} },
  { Global = "BuffOnHealBuildingBlocks", New = true, Value = {
    { Function = BBIf, Params = { Src1Var = "Health", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Target", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "HealingBonus", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 1, DestVar = "Factor", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "Factor", Src2Value = 0, DestVar = "EffectiveHeal", MathOp = MO_MULTIPLY } },
      { Function = BBSetReturnValue, Params = { SrcVar = "EffectiveHeal" } },
    } },
    } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBRequireVar", Where = { RequiredVar = "CCReduc" }, Count = 1, Set = { RequiredVar = "HealingBonus" } },
  -- The 3.12 file preloads trundle_w_speed_buff; the 3.11 replay shows it with each addition and renewal of this buff, every 0.25 s,
  -- and removes it with the buff (749 of 756, 0.26 s after it). Its emitter never ends by itself.
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundle_w_speed_buff.troy", Flags = 0, EffectIDVar = "Speed312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", New = true, Value = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Speed312", EffectIDVarTable = "InstanceVars" } },
  } },
}
