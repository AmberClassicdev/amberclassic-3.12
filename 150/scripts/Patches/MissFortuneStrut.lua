-- NOT RETAIL. MissFortuneStrut (1.0.0.132 script) at 3.12.
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) each time Strut's wait began again
-- (MissFortuneStrutDebuff, which no client is sent): 769 times in 2 games, the end 5 s later.
Patches = {
  { Global = "BuffOnAllowAddBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneStrutDebuff" }, Count = 9, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "MissFortuneStrutDebuff", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneStrutDebuff" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "MissFortuneStrutDebuff", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
