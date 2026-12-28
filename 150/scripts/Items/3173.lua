-- NOT RETAIL. Eleisa's Miracle (3.12). Client text of 3.12: "[client text]" (ItemSummonerCooldown.cs), "[client text]" The buff kept is
-- ItemMiraclePermanentBlessing, with Eleisas_Miracle_upgrade on the holder (Riot's 3.11 replays; both files are in the 3.12 client).
OnActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SrcVar = "Lvl" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Progress", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Progress", ValueVarTable = "InstanceVars", Index = 1,
      SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Lvl" } },
  { Function = BBMath, Params = { Src1Var = "Lvl", Src1Value = 0, Src2Var = "Level", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Progress", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Progress", ValueVarTable = "InstanceVars", Index = 1,
      SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBIf, Params = { Src1Var = "Progress", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3173},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Eleisas_Miracle_upgrade.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemMiraclePermanentBlessing",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBConsumeItem312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot" } },
    } },
  } },
}
