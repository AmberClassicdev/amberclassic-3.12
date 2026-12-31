-- NOT RETAIL: written for Amberline (150/scripts/README.md). Cell Division's 300 s, which cooldown reduction does not shorten.
PersistsThroughDeath = true
OnBuffDeactivateBuildingBlocks = {
  -- 3.12 replays: the passive icon's timer cleared when the wait ran out (end at that moment, length 0; 10 of 10 in 2 games).
  { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthReady",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
