-- NOT RETAIL. RegenerationRune (1.0.0.132 script: the buff that starts the "bank" of a big camp monster left alive for 45 s, MonsterBankSmall:
-- up to 37.5 experience and 5.7 gold more). Patch notes V1.0.0.152: the banking system "has been removed". 18 replays of 3.12: the experience
-- a big wolf, wraith or golem pays does not grow while it is alive. The 3.12 script ships without code and the 132 one runs.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MonsterBankSmall" }, Blocks = {} },
}
