-- NOT RETAIL. Athene's Unholy Grail (3.12). Client text of 3.12: "+20% Cooldown Reduction" (not unique), "[client text]", "[client text]" (the buff
-- ChaliceOfHarmony, shared with Chalice of Harmony and Mikael's Crucible).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.2 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 9, TrackTimeVar = "LastPassive",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChaliceOfHarmony",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3174},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
      { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.12, DestVar = "Restore", MathOp = MO_MULTIPLY } },
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Restore" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "athenesunholygrail_manarestore_tar.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
ItemOnAssistBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3174},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
      { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.12, DestVar = "Restore", MathOp = MO_MULTIPLY } },
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Restore" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "athenesunholygrail_manarestore_tar.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
