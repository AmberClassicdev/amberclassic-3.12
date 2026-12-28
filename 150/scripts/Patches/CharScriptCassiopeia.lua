-- NOT RETAIL. Twin Fang's tooltip (3.12): @f1@ is its ability power part, the ratio its script deals (Effect4).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "FangAP" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "FangRatio", Effect = 4, SpellName = "CassiopeiaTwinFang" } },
    { Function = BBMath, Params = { Src1Var = "FangAP", Src1Value = 0, Src2Var = "FangRatio", Src2Value = 0, DestVar = "FangAP", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "FangAP", Index = 1, SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
