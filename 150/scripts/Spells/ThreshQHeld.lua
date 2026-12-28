-- NOT RETAIL: written for Amberline (150/scripts/README.md). Thresh while he holds a unit on Death Sentence's chain: he walks but does not
-- attack (wiki), and the slot is ThreshQLeap. It ends with the stun or with the leap.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetSpell, Params = { SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ThreshQLeap",
      TargetVar = "Owner" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 0, Src = 0.5, BroadcastEvent = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetSpell, Params = { SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ThreshQ",
      TargetVar = "Owner" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "ThreshQReady", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
      DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 0, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
}
