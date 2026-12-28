-- NOT RETAIL. LeblancMIApplicator (1.0.0.132 script): LeblancPassiveCooldown is BUFF_Internal at 3.12, so no client is sent it.
-- The replays of 3.11 and 3.12 show 63 of LeBlanc's images and never this buff, on her or on them.
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LeblancPassiveCooldown" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}
