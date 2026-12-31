-- NOT RETAIL. ManaBarrierCooldown (1.0.0.132 script): the 3.12 file of the script sets PersistsThroughDeath, and in the 3.11 and 3.12 replays the buff outlives its holder (33 of 33).
-- 3.12 replays: when the wait ran out, Riot's server cleared the passive icon's timer (end at that moment, length 0; 5 of 5 in 2 games).
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0 } },
  } },
}
