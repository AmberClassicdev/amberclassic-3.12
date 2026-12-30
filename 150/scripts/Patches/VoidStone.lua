-- NOT RETAIL. VoidStone (1.0.0.132 script). 3.11 and 3.12 replays: the hit that starts the attack speed counts too, 0.15 % for each point of
-- damage taken (102.0 damage gives 0.153). The script started from zero and counted from the next hit.
Patches = {
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VoidStoneAttackSpeedBoost" }, Count = 1, Before = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.0015, DestVar = "AttackSpeedBoost",
        DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  } },
}
