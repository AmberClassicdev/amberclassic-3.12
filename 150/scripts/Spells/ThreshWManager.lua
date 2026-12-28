-- NOT RETAIL: written for Amberline (150/scripts/README.md). The unit at the point of Dark Passage waits for the lantern.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.44, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LanternPos" } },
    { Function = BBSpawnMinion, Params = { Name = "ThreshLantern", Skin = "ThreshLantern", AiScript = "idle.lua", PosVar = "LanternPos",
        Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
        IgnoreCollision = true, Placemarker = false, VisibilitySize = 500, DestVar = "Lantern", GoldRedirectTargetVar = "Attacker" } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Lantern_Null", ScaleTime = 6, TargetVar = "Attacker", Loop = false,
        Blend = true, Lock = false, Riot150Standup = true } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Lantern", AttackerVar = "Attacker", BuffName = "ThreshLanternVisualBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 7, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
