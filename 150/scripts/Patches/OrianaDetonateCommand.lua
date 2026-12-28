-- NOT RETAIL. OrianaDetonateCommand, Command: Shockwave (R) (1.0.0.132 script). Riot's 1.0.0.151/152 servers throw a victim 324 to 325 units
-- (0x61: 775, gravity 25; Orianna unchanged in 151 and 152): the script counts Distance from a point 425 behind the victim, so 750, not the 790 of 132 (365).
-- The type of MoveAwayCollision in the 3.12 replays is Knockback (85 adds measured).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Distance", SrcValue = 790 }, Set = { SrcValue = 750 } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MoveAwayCollision", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
}
