-- NOT RETAIL. The type of JarvanIVDragonStrikePH2 in the 3.12 replays is Knockup (196 adds measured).
-- The type of JarvanIVDragonStrikePH2 in the 3.12 replays is Knockup (196 adds measured).
-- The type of JarvanIVDragonStrikePH2 in the 3.12 replays is Knockup (196 adds measured).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "JarvanIVDragonStrikePH2", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Knockup } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "JarvanIVDragonStrikePH2", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Knockup } },
  { Global = "BuffOnMoveEndBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "JarvanIVDragonStrikePH2", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Knockup } },
}
