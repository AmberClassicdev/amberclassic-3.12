-- NOT RETAIL. RegenerationRune (1.0.0.132 script): MonsterBankSmall is BUFF_Internal at 3.12, so no client is sent it.
-- The replays of 3.11 and 3.12 show the camp monsters' RegenerationRuneAura and never this buff.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MonsterBankSmall" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}
