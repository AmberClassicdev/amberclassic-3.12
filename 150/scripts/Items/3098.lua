-- NOT RETAIL. Kage's Lucky Pick (3.12). Client text of 3.12: "[client text]". Shard of True Ice
-- (3092) has the same named passive: one of them counts. The tooltip counts the gold earned (@f1@): Riot's 3.12 replays send it in steps of
-- 1.25 every 2.5 seconds.
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Earned", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Earned", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3092, 3098},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatGoldPer10Mod, TargetVar = "Owner", Delta = 5 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 2.5, TrackTimeVar = "LastGold",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3092, 3098},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Earned", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1.25,
          DestVar = "Earned", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Earned", ValueVarTable = "InstanceVars", Index = 1,
          SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
    } },
  } },
}
