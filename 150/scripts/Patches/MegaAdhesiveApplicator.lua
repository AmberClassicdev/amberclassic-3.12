-- NOT RETAIL. MegaAdhesiveApplicator (1.0.0.132 script, Singed's W): the slow lasts 0.3 s after a unit leaves the pool, renewed every 0.25 s (3.11 replays:
-- 588 of 600 adds; no 3.12 replay has it, and no patch note from V3.11 to V3.12 changes the spell); the 132 script gives 0.5 s.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MegaAdhesiveTarget" }, Count = 1, Set = { Duration = 0.3 } },
}
