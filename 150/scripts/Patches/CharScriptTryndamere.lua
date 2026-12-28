-- NOT RETAIL. Bloodlust's tooltip (3.12): @f2@ is the ability power part of the heal per Fury, 0.012.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "FuryAP" } },
    { Function = BBMath, Params = { Src1Var = "FuryAP", Src1Value = 0, Src2Value = 0.012, DestVar = "FuryAP", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "FuryAP", Index = 2, SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
