-- NOT RETAIL. XenZhaoComboAutoFinish (1.0.0.132 script) at 1.0.0.150: Three Talon Strike's cooldown, which the script sets when the combo ends, is read from the
-- player's 150 data (XenZhaoComboTarget Cooldown of the rank: 9/8/7/6/5, Xin Zhao's wiki page of October 2012) instead of 10 at every rank.
-- 3.11 server: the strikes land on turrets too (6, 6 and 5 strikes), so the two conditions on the target look at Xin Zhao himself and let all pass.
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, Count = 1, Set = { Src1Var = "Owner" } },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, Count = 1, Set = { Src1Var = "Owner" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "CooldownByLevel" },
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "CooldownByLevel", SpellName = "XenZhaoComboTarget", DataField = "Cooldown",
      DataFieldByLevel = true, LevelVar = "Level" } } },
}
