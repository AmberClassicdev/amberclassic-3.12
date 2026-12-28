-- NOT RETAIL. Rod of Ages (Crystal Scar) (3.12). Client text of 3.12: "[client text]", "[client text]" (shared with Catalyst the Protector). The tooltip shows the three totals (@f1@ to @f3@).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Stacks", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetTime, Params = { DestVar = "LastStack", DestVarTable = "InstanceVars" } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 20, DestVar = "Pool",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 2, DestVar = "Power",
      MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Pool" } },
  { Function = BBIncFlatPARPoolMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 0, DeltaVar = "Pool" } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Power" } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Value2 = 10, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 40, TrackTimeVar = "LastStack",
        TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Stacks",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "RodofAges_itm.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
          Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 20, DestVar = "Pool",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Stacks", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 2, DestVar = "Power",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Pool", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Pool", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Power", Index = 3, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBIf, Params = { Src1Var = "Lvl", Src2Var = "Level", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3010, 3027, 3029},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "CatalystHeal",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 8.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
