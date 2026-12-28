-- NOT RETAIL: written for Amberline (150/scripts/README.md). The time Zed has to trade places with the shadow of Living Shadow.
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ZedShadowDash",
      TargetVar = "Owner" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "ZedWReady", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
      DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 1, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
}
