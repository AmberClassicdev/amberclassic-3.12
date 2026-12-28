-- NOT RETAIL. The bonus also shows as the counter NasusQStacks (3.12 replays: type 26, 25000 seconds, added once at the first kill, its number is the bonus
-- damage: 3, 6, 9...).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "NasusQStacks" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "NasusQStacks", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_AmmoStack, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
    { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "NasusQStacks", Counter = 0, CounterVar = "DamageBonus", CounterVarTable = "CharVars" } },
  } },
}
