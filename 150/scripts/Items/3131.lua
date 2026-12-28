-- NOT RETAIL. Sword of the Divine (3.12). Client text of 3.12: "+45% Attack Speed", "[client text]" Not unique. The active is Spells/ItemSoTD.lua.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBGetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Left" } },
  { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.45 } },
  } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Left" } },
    { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.5, DestVar = "Left", MathOp = MO_MULTIPLY } },
      { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 0, SrcVar = "Left" } },
    } },
  } },
}
