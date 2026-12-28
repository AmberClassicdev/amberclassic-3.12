-- NOT RETAIL. CharScriptMalphite (1.0.0.132 script) at 3.12.
-- Ground Slam's tooltip (3.12): @f2@ is its 0.2 ability power.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SlamAP" } },
    { Function = BBMath, Params = { Src1Var = "SlamAP", Src1Value = 0, Src2Value = 0.2, DestVar = "SlamAP", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "SlamAP", Index = 2, SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
