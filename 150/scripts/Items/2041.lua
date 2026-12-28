-- NOT RETAIL. Crystalline Flask (3.12). Client text of 3.12: "[client text]" The use
-- is Spells/ItemCrystalFlask.lua.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastRefill",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Charges" } },
    { Function = BBIf, Params = { Src1Var = "Charges", Value2 = 3, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBIsNearShop312, Params = { UnitVar = "Owner", DestVar = "AtShop" } },
      { Function = BBIf, Params = { Src1Var = "AtShop", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Charges = 3 } },
      } },
    } },
  } },
}
