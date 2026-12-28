-- NOT RETAIL: written for Amberline (150/scripts/README.md). Cell Division's icon. Each of Zac's abilities that hits an enemy drops one
-- chunk (Riot = the 3.11 and 3.12 replays (3 games with Zac). 131 of 160 Q, one each): see ZacWGooMove. The tooltips of Q, W and E show
-- their price, 4 percent of his current health; the buff's own number is what a chunk gives back, 4 percent of his maximum health rounded
-- down (Riot). That he grows with his health (ZacSizeScale) is left out: by how much was not found.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Most", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Value = 0.04, DestVar = "Most", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Value = 1, DestVar = "Most", MathOp = MO_ROUNDDOWN } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Most" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.04, DestVar = "Price", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Price", Index = 1, SlotNumber = 0, SlotType = SpellSlots,
      SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Price", Index = 4, SlotNumber = 1, SlotType = SpellSlots,
      SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Price", Index = 1, SlotNumber = 2, SlotType = SpellSlots,
      SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
}
