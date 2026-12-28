-- NOT RETAIL. Umbra Blades' tooltip buff stands for the whole game (3.12 replays: type Aura, 25000 seconds).
-- 3.12 replays: the readiness of Umbra Blades itself is never announced (67 empowered attacks, no add): an internal buff.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "NocturneUmbraBlades" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "CharOnHitUnitBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "NocturneUmbraBlades" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "NocturneUmbraBladesTooltip", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
