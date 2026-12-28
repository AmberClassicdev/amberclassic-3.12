-- NOT RETAIL: written for Amberline (150/scripts/README.md). Thresh while Death Sentence flies: no walk, no attack, and no Flash during the
-- 0.5 s wind-up (patch notes, V3.08).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Sealed", DestVarTable = "InstanceVars", SrcValue = 1 } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 0, SpellbookType = SPELLBOOK_SUMMONER,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
  { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 0, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_SUMMONER } },
  } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 1, SpellbookType = SPELLBOOK_SUMMONER,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
  { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_SUMMONER } },
  } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Sealed", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Age", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.49, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Sealed", DestVarTable = "InstanceVars", SrcValue = 0 } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 0, SpellbookType = SPELLBOOK_SUMMONER,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
      { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 0, TargetVar = "Owner",
            SpellbookType = SPELLBOOK_SUMMONER } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 1, SpellbookType = SPELLBOOK_SUMMONER,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
      { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner",
            SpellbookType = SPELLBOOK_SUMMONER } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Sealed", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 0, SpellbookType = SPELLBOOK_SUMMONER,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
    { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 0, TargetVar = "Owner",
          SpellbookType = SPELLBOOK_SUMMONER } },
    } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Summoner", SpellSlotValue = 1, SpellbookType = SPELLBOOK_SUMMONER,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellName } },
    { Function = BBIf, Params = { Src1Var = "Summoner", Value2 = "SummonerFlash", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner",
          SpellbookType = SPELLBOOK_SUMMONER } },
    } },
  } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
