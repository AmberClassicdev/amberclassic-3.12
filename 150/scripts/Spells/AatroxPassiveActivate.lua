-- NOT RETAIL: written for Amberline (150/scripts/README.md). Blood Well's 225 s, from the end of the stasis (Riot).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetResourceState312, Params = { TargetVar = "Owner", State = 1 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveReady",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
