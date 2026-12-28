-- NOT RETAIL: written for Amberline (150/scripts/README.md). Cell Division's icon. Each of Zac's abilities that hits an enemy drops one
-- chunk (Riot = the 3.11 and 3.12 replays (3 games with Zac). 131 of 160 Q, one each): see ZacWGooMove. The tooltips of Q, W and E show
-- their price, 4 percent of his current health; the buff's own number is what a chunk gives back, 4 percent of his maximum health rounded
-- down (Riot). He grows and shrinks with his health: 0.7 of his model's size at no health, 1 at full health without bonus health, 0.00015
-- more a point of bonus health up to 1.35 (Riot, the scale sent for him 8 565 times in three 3.11 and 3.12 games: 88 percent within 0.0012
-- of that, the others while his health was falling or rising). The client has a ZacSizeScale buff, which Riot's servers never sent.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Most", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBIf, Params = { Src1Var = "Most", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 95, DestVar = "Base", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Base", Src1Value = 0, Src2Value = 455, DestVar = "Base", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Var = "Base", Src2Value = 0, DestVar = "Extra",
        MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 0.00015, DestVar = "Extra", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 0, DestVar = "Extra", MathOp = MO_MAX } },
    { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 0.35, DestVar = "Extra", MathOp = MO_MIN } },
    { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 0.3, DestVar = "Full", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "Most", Src2Value = 0, DestVar = "Part",
        MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0, DestVar = "Part", MathOp = MO_MAX } },
    { Function = BBMath, Params = { Src1Var = "Full", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Scale",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Scale", Src1Value = 0, Src2Value = 0.3, DestVar = "Scale", MathOp = MO_SUBTRACT } },
    { Function = BBIncScaleSkinCoef, Params = { OwnerVar = "Owner", Scale = 0, ScaleVar = "Scale" } },
  } },
}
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
