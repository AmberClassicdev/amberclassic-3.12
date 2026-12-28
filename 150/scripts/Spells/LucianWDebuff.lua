-- NOT RETAIL: written for Amberline (150/scripts/README.md). Marked by Ardent Blaze: each damage Lucian deals to the unit gives him
-- LucianWBuff again (Riot). The burst that marks it does not.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_W_Mark.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}
BuffOnTakeDamageBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Marker" } },
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Marker", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "LucianMarking", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Marker", AttackerVar = "Marker", BuffName = "LucianWBuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
