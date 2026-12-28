-- NOT RETAIL. Orb of Winter (3.12). Client text of 3.12: "[client text]" 9 seconds and 30 + 10 for each level (Riot's 3.12 replays; wiki, 2013).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LastDamage", DestVarTable = "InstanceVars", SrcValue = -9 } },
}
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "Now" } },
    { Function = BBSetVarInTable, Params = { DestVar = "LastDamage", DestVarTable = "InstanceVars", SrcVar = "Now" } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBMath, Params = { Src1Var = "Lvl", Src1Value = 0, Src2Value = 10, DestVar = "Amount", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Amount", Src1Value = 0, Src2Value = 30, DestVar = "Amount", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "Nine", SrcValue = 9 } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Nine", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Amount", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3112},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetTime, Params = { DestVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "LastDamage", Src2VarTable = "InstanceVars", Src2Value = 0,
          DestVar = "Quiet", MathOp = MO_SUBTRACT } },
      { Function = BBIf, Params = { Src1Var = "Quiet", Value2 = 9, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Given", Src1VarTable = "InstanceVars", Src2Var = "LastDamage",
            Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemAvalanche",
              ResetDuration = 0 } },
          { Function = BBSetVarInTable, Params = { DestVar = "Given", DestVarTable = "InstanceVars", SrcVar = "LastDamage",
              SrcVarTable = "InstanceVars" } },
          { Function = BBSetVarInTable, Params = { DestVar = "Shield", DestVarTable = "NextBuffVars", SrcVar = "Amount" } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "ItemAvalanche_activate.troy", BindObjectVar = "Owner",
              TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
              FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemAvalanche",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemAvalanche", ResetDuration = 0 } },
}
