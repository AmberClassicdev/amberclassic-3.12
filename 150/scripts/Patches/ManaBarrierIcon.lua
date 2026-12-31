-- NOT RETAIL. ManaBarrierIcon (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the cooldown mark is an Aura (44 adds, replays of 3.11 and 3.12).
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) as this wait began: with ManaBarrierCooldown, 90 s (5 of 5 in 2 games; ManaBarrierCooldown.lua clears it at the end).
Patches = {
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ManaBarrierCooldown" }, Count = 1, Set = { BuffType = BUFF_Aura } },
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ManaBarrierCooldown" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "ManaBarrierCooldown", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
