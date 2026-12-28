-- NOT RETAIL. CatalystHeal, Valor's Reward of Catalyst the Protector and Rod of Ages (3.12 client text: 150 health and 200 mana over 8
-- seconds). Sixteen parts, one each half second, as in the 1.0.0.132 script; Riot's 3.12 replays: a buff of 8.5 seconds.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Parts", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "env_manaheal.troy", BindObjectVar = "Owner", TargetObjectVar = "Target",
      Flags = 0, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastHeal",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Parts", Src1VarTable = "InstanceVars", Value2 = 16, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Parts", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Parts",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 9.375 } },
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 12.5, PARType = PAR_MANA } },
    } },
  } },
}
