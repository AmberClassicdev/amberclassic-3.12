-- NOT RETAIL. The 1.0.0.150 record of this monster (DATA/Characters/Wraith/Wraith.inibin) already holds the changes its 1.0.0.132 character
-- script makes when it spawns (the BBIncPermanent* blocks of CharOnActivate): each 150 value is the 132 value plus the script's delta.
-- The 150 script ships without code and the 132 one runs, so it would add each delta a second time. This patch sets them to 0.
-- 3.12: LifestealAttack is BUFF_Internal, which no client is sent; the replays of 3.11 and 3.12 never show it on a camp monster.
Patches = {
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LifestealAttack" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBIncPermanentExpReward", Where = { Delta = 33 }, Set = { Delta = 0 } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBIncPermanentStat", Where = { Stat = "IncPermanentFlatPhysicalDamageMod", Delta = 1 }, Set = { Delta = 0 } },
}
