-- NOT RETAIL. ZhonyasHourglass (1.0.0.132 script), the active of Zhonya's Hourglass and, in 3.12, of Wooglet's Witchcap (3090). The Witchcap's
-- stasis is the buff WoogletsWitchcap (41 of 41 uses in 12 games of 3.11 to 3.13; the 3.12 stub of this script preloads it). None of these games had both buffs.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ZhonyasRingShield" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 0 } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 1, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 2, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 3, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 4, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 5, ItemIDs = { 3090 }, DestVar = "Witchcap" } },
    { Function = BBIf, Params = { Src1Var = "Witchcap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Holds", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Holds", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WoogletsWitchcap",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Invulnerability, MaxStack = 1, NumberOfStacks = 1,
          Duration = 2.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}
