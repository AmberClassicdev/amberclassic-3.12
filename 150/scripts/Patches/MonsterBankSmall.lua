-- NOT RETAIL. MonsterBankSmall (1.0.0.132 script): MonsterBankBig is BUFF_Internal at 3.12, so no client is sent it.
-- The replays of 3.11 and 3.12 show the camp monsters' RegenerationRuneAura and never this buff.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MonsterBankBig" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}
