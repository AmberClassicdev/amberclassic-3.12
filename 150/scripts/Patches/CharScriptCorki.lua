-- NOT RETAIL. Missile Barrage reloads in 12 / 10 / 8 seconds by rank; the tooltip shows this value and the next rank's, both with cooldown reduction (3.12 replays).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ChargeCooldown" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "ChargeCooldown", SrcValueByLevel = { 12, 10, 8 } } },
    } },
    { Function = BBMath, Params = { Src1Var = "ChargeCooldown", Src1Value = 0, Src2Value = 2, DestVar = "NextCharge312", MathOp = MO_SUBTRACT } },
  } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSetSpellToolTipVar", Where = { ValueVar = "ChargeCooldown" }, Count = 1, Before = {
    { Function = BBMath, Params = { Src1Var = "NextCharge312", Src1Value = 0, Src2Var = "CooldownMod", Src2Value = 0, DestVar = "NextCharge312", MathOp = MO_MULTIPLY } },
  }, Blocks = {
    { Function = "Matched" },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "NextCharge312", Index = 2, SlotNumber = 3, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  } },
}
