-- NOT RETAIL. LeblancPassive (1.0.0.132 script): LeblancPassiveCooldown is BUFF_Internal at 3.12, so no client is sent it.
-- The replays of 3.11 and 3.12 show 63 of LeBlanc's images and never this buff, on her or on them.
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) as this wait began (LeblancPassiveCooldown, which no client is sent): 18 times in 2 games, the end 60 s later.
Patches = {
  { Global = "BuffOnTakeDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LeblancPassiveCooldown" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "BuffOnTakeDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LeblancPassiveCooldown" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "LeblancPassiveCooldown", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
