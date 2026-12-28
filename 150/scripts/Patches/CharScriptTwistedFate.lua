-- NOT RETAIL. CharScriptTwistedFate (1.0.0.132 character script) gives SecondSight to his whole team every 4 seconds. Since V3.10 the passive is his
-- alone (3.12 tooltip); 3.12 replay: SecondSight is on Twisted Fate only, once, for 25000 s.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBForEachUnitInTargetArea", Count = 1, Blocks = {} },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBForEachUnitInTargetArea", Count = 1, Blocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SecondSight", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true,
      BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
