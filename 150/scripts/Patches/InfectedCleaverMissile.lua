-- NOT RETAIL. InfectedCleaverMissile, the cleaver of Dr. Mundo's Q (1.0.0.132 script). Its damage is capped at 300/400/500/600/700 against minions and
-- monsters only (wiki, October 2013); the 1.0.0.132 script caps champions too. No patch note tells of the change and no record settles it (owner's choice).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { Src1Var = "tempDamage", Src2Var = "MaxDamage", MathOp = MO_MIN }, Count = 3, Blocks = {
    { Function = "Matched" },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "tempDamage", Src1Value = 0, Src2Value = 0, DestVar = "DamageDealt", MathOp = MO_ADD } },
    } },
  } },
}
