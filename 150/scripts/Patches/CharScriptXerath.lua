-- NOT RETAIL. CharScriptXerath (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- Locus of Power (W) ignores Effect2 percent of the magic resist, by rank.
Patches = {
  { Global = "CharOnSpellCastBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MagicPen" }, Count = 1,
    Blocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent312", Effect = 2, SpellName = "XerathLocusOfPower", LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "Percent312", Src1Value = 0, Src2Value = 100, DestVar = "MagicPen", DestVarTable = "NextBuffVars", MathOp = MO_DIVIDE } },
    } },
}
