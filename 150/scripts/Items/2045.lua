-- NOT RETAIL. Ruby Sightstone (3.12). Client text of 3.12: "[client text]" The use is Spells/ItemGhostWard.lua. Tooltip @f2@: the wards placed, out of 3.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastRefill",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Charges" } },
    { Function = BBIf, Params = { Src1Var = "Charges", Value2 = 5, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBIsNearShop312, Params = { UnitVar = "Owner", DestVar = "AtShop" } },
      { Function = BBIf, Params = { Src1Var = "AtShop", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Charges = 5 } },
      } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastCount",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBKeepNewestWards312, Params = { OwnerVar = "Owner", BuffName = "ItemGhostWard", DestVar = "Placed" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Placed", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
        SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  } },
}
