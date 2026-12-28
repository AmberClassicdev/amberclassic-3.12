-- NOT RETAIL. AkaliTwinDisciplines (1.0.0.132 script): the two halves of the passive are not told to the clients in 3.12 (0 add of AkaliTwinAP and
-- AkaliTwinDmg in the 3.11 to 3.13 replays, 4 games with Akali), so they are BUFF_Internal. AkaliTwinDisciplines itself is the icon.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AkaliTwinAP" }, Count = 1, Set = { BuffType = BUFF_Internal } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AkaliTwinDmg" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}
