-- NOT RETAIL: written for Amberline (150/scripts/README.md). Thresh while he holds a unit on Death Sentence's chain: he walks but does not
-- attack (wiki), and the slot is ThreshQLeap. It ends with the stun or with the leap.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetSpell, Params = { SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ThreshQLeap",
      TargetVar = "Owner" } },
  -- 3.11 to 3.13 replays: 0.50 on a champion (149 of 149), 0 on any other unit (25 of 25).
  { Function = BBSetVarInTable, Params = { DestVar = "Wait", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ThreshQPrey", SrcVarTable = "CharVars" } },
  { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Wait", SrcValue = 0.5 } },
  } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 0, Src = 0, SrcVar = "Wait", BroadcastEvent = false } },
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
