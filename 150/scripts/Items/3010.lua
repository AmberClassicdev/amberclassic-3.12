-- NOT RETAIL. Catalyst the Protector (3.12). Client text of 3.12: "[client text]" Shared with Rod of Ages. Riot's 3.11 and 3.12 replays: 8 seconds
-- with the Catalyst, 8.5 with Rod of Ages (30 heroes, each first the one and then the other).
OnActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBIf, Params = { Src1Var = "Lvl", Src2Var = "Level", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3010, 3027, 3029},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "CatalystHeal",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
