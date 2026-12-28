-- NOT RETAIL. Runaan's Hurricane (3.12). Client text of 3.12: "[client text]" Riot's 3.12 replays: @f1@ is half the attack
-- damage and @f2@ the attack damage. The bolts are in Spells/ItemHurricane.lua.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Half", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TotalAD", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3085},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastOrb", TrackTimeVarTable = "InstanceVars",
        ExecuteImmediately = true }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemHurricane",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
