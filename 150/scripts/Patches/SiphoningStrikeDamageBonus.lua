-- NOT RETAIL. The bonus also shows as the counter NasusQStacks (3.12 replays: type 26, 25000 seconds, its count is the bonus damage).
-- That packet with a counter does not exist here, so the count is the stacks of an aura, 254 at most (as DravenPassiveStacks); the tooltip has the full number.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "NasusQStacks", BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_AmmoStack, MaxStack = 254, NumberOfStacks = 0, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, NumberOfStacksVar = "DamageBonus", NumberOfStacksVarTable = "InstanceVars" } },
  } },
}
