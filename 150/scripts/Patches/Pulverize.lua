-- NOT RETAIL. Pulverize (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the knock-up is a Knockup of 1.5 s and no Stun buff follows it (46 adds in the replays of 3.11).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Pulverize" }, Count = 1, Set = { BuffType = BUFF_Knockup, Duration = 1.5 } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBApplyStun", Count = 1, Blocks = {} },
}
