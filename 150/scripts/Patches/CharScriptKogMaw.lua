-- NOT RETAIL. CharScriptKogMaw (1.0.0.132 script): KogMawCausticSpittle is BUFF_Internal at 3.12, so no client is sent it.
-- The three replays of 3.11 and 3.12 with Kog'Maw never show the buff of his Q's passive on him.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "KogMawCausticSpittle" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}
