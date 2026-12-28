-- NOT RETAIL. Shatter (W) (1.0.0.132 script) with the V3.03 and V3.04 changes: the damage also scales with 20% of Taric's armor (30% in V3.03).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { SpellDamageRatio = 0.6 }, Count = 1,
    Before = {
      { Function = BBGetStat, Params = { Stat = GetArmor, TargetVar = "Attacker", DestVar = "Armor312" } },
      { Function = BBMath, Params = { Src1Var = "Armor312", Src1Value = 0, Src2Value = 0.2, DestVar = "ArmorDamage312", MathOp = MO_MULTIPLY } },
    },
    Set = { DamageVar = "ArmorDamage312" } },
}
