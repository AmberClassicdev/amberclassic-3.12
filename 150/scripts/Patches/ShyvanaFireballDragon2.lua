-- NOT RETAIL. ShyvanaFireballDragon2 (1.0.0.132 script): the armor reduction is a BUFF_Shred, as in Riot's replays (1.0.0.151 and 1.0.0.152: every
-- ShyvanaFireballMissile and ShyvanaFireballMissileMinion goes out with type 27, 4 seconds, in both forms; 1.0.0.151 changed nothing of Shyvana).
-- Patch notes V3.9 and the 3.12 tooltip, Flame Breath: 80/115/150/185/220 damage (80 to 260 before), through every unit it hits, no armor reduction, a
-- 5 s debuff (4 before) under which her attacks deal 2% of the target's maximum health. 3.12 replay: buff type 3, 5 s, several units for one shot.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissile" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissileMinion" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "SpellBaseDamage" }, Count = 1, Set = { SrcValueByLevel = { 80, 115, 150, 185, 220 } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissile" }, Count = 1, Set = { Duration = 5, BuffType = BUFF_CombatDehancer } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissileMinion" }, Count = 1, Set = { Duration = 5, BuffType = BUFF_CombatDehancer } },
}
