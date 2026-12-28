-- NOT RETAIL. In 3.12 every charge casts HowlingGaleSpell (HowlingGaleSpell1 to 3 have no data left); the whirlwind goes 1100 units and 200 more per second of charge (replays: 1100 to 1700).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetSpell", Where = { SpellName = "HowlingGaleSpell1" }, Count = 1, Set = { SpellName = "HowlingGaleSpell" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetSpell", Where = { SpellName = "HowlingGaleSpell2" }, Count = 1, Set = { SpellName = "HowlingGaleSpell" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetSpell", Where = { SpellName = "HowlingGaleSpell3" }, Count = 1, Set = { SpellName = "HowlingGaleSpell" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellCast", Count = 1, Before = {
    { Function = BBMath, Params = { Src1Var = "LifeTime", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 3, MathOp = MO_MIN, DestVar = "GaleCharge", DestVarTable = "CharVars" } },
    { Function = BBMath, Params = { Src1Var = "GaleCharge", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 200, DestVar = "GaleReach", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "GaleReach", Src1Value = 0, Src2Value = 1100, DestVar = "GaleReach", MathOp = MO_ADD } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Other1", Distance = 0, DistanceVar = "GaleReach", OffsetAngle = 0, PositionVar = "GaleEnd" } },
  }, Set = { PosVar = "GaleEnd" } },
}
