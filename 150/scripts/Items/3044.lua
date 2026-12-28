-- NOT RETAIL. Phage (3.12). Client text of 3.12: "[client text]" Halved for ranged champions.
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3184, 3078, 3044},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 10.0 } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 20 } },
        } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemPhageMiniSpeed",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3184, 3078, 3044},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 30.0 } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 60 } },
    } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemPhageSpeed",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
