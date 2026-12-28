-- NOT RETAIL. MaokaiTrunkLine, Arcane Smash (Q) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The slow is Effect3 percent, by rank.
-- 3.12: the push is a Knockback (65 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MoveSpeedMod" }, Count = 1,
    Blocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent312", Effect = 3, SpellName = "MaokaiTrunkLine" } },
      { Function = BBMath, Params = { Src1Var = "Percent312", Src1Value = 0, Src2Value = -100, DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", MathOp = MO_DIVIDE } },
    } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MaokaiTrunkLineStun" }, Count = 3, Set = { BuffType = BUFF_Knockback } },
}
