-- NOT RETAIL. VolibearPassiveHealCheck (1.0.0.132 script): the passive's cooldown shows as a BUFF_Aura, as in Riot's replays (1.0.0.151 to
-- 1.0.0.154: all 102 VolibearPassiveCD go out with type 1, 120 seconds). The patch notes name no such change after 1.0.0.150.
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) as this wait began: with VolibearPassiveCD, 120 s (15 of 15 in 2 games).
Patches = {
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VolibearPassiveCD" }, Count = 1, Set = { BuffType = BUFF_Aura } },
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VolibearPassiveCD" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "VolibearPassiveCD", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
