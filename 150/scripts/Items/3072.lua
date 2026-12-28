-- NOT RETAIL. The Bloodthirster (3.12). Client text of 3.12: "[client text]" Not unique:
-- each copy grows. Riot's 3.12 replays: the half kept is rounded down (5 to 2, 13 to 6, 25 to 12: 31 odd cases of 31).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Stacks", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Stacks",
      DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 30, DestVar = "Stacks",
      DestVarTable = "InstanceVars", MathOp = MO_MIN } },
}
ItemOnDeathBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.5, DestVar = "Kept",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Kept", Src1Value = 0, Src2Value = 0, DestVar = "Stacks", DestVarTable = "InstanceVars",
      MathOp = MO_ROUNDDOWN } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Stacks",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.002, DestVar = "Steal",
      MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Steal" } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Stacks", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.2, DestVar = "Shown",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Shown", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
