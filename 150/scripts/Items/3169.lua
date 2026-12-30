-- NOT RETAIL. Bonetooth Necklace with 9 to 13 trophies: same item as 3166 (see Items/3166.lua for the sources), other icon.
OnActivateBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "RengarTrophyCarry", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0, DestVar = "Trophies",
      DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "RengarTrophyCarry", DestVarTable = "CharVars", SrcValue = 0 } },
  -- UpdateSelfBuffStats can run before the first UpdateSelfBuffActions.
  { Function = BBSetVarInTable, Params = { DestVar = "Effective", DestVarTable = "InstanceVars", SrcVar = "Trophies", SrcVarTable = "InstanceVars" } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Trophies",
        DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 14, DestVar = "Trophies",
        DestVarTable = "InstanceVars", MathOp = MO_MIN } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "rengar_vo_trophy4.troy", Flags = 0, EffectIDVar = "Line",
            TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 9, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "rengar_vo_trophy5.troy", Flags = 0, EffectIDVar = "Line",
            TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
}
ItemOnAssistBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Trophies",
      DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 14, DestVar = "Trophies",
      DestVarTable = "InstanceVars", MathOp = MO_MIN } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "rengar_vo_trophy4.troy", Flags = 0, EffectIDVar = "Line",
          TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 9, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "rengar_vo_trophy5.troy", Flags = 0, EffectIDVar = "Line",
          TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
ItemOnDeathBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Trophies",
      DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "Trophies",
      DestVarTable = "InstanceVars", MathOp = MO_MAX } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastSync", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Effective", SrcVar = "Trophies", SrcVarTable = "InstanceVars" } },
    { Function = BBGetBuffCountFromAll, Params = { TargetVar = "Owner", BuffName = "KhazixHuntVictoryR", DestVar = "Victory" } },
    { Function = BBIf, Params = { Src1Var = "Victory", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Effective", Src1Value = 0, Src2Value = 14, DestVar = "Effective", MathOp = MO_MAX } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "Effective", DestVarTable = "InstanceVars", SrcVar = "Effective" } },
    { Function = BBGetBuffCountFromAll, Params = { TargetVar = "Owner", BuffName = "RengarTrophyStacks", DestVar = "Shown" } },
    { Function = BBIf, Params = { Src1Var = "Shown", Src2Var = "Effective", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks", NumStacks = 100 } },
      { Function = BBIf, Params = { Src1Var = "Effective", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks",
            BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 100, NumberOfStacks = 0,
            NumberOfStacksVar = "Effective", Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
            IsHiddenOnClient = true } },
      } },
    } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Effective", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
        SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3166 } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3167 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3168 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 9, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3169 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Trophies", Src1VarTable = "InstanceVars", Value2 = 14, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3171 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Victory", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wanted", SrcValue = 3175 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Wanted", Value2 = 3169, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "RengarTrophyCarry", DestVarTable = "CharVars", SrcVar = "Trophies", SrcVarTable = "InstanceVars" } },
      { Function = BBReplaceItem312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDVar = "Wanted", ItemID = 0 } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 2, DestVar = "Damage", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", DeltaVar = "Damage", Delta = 0 } },
  { Function = BBIf, Params = { Src1Var = "Effective", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorPenetrationMod, TargetVar = "Owner", Delta = 10 } },
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.05 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Effective", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 25 } },
  } },
}
OnDeactivateBuildingBlocks = {
  -- The next item keeps the count on Rengar when this one only changes.
  { Function = BBMath, Params = { Src1Var = "RengarTrophyCarry", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0, DestVar = "Carried",
      MathOp = MO_ADD } },
  { Function = BBIf, Params = { Src1Var = "Carried", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks", NumStacks = 100 } },
  } },
}
