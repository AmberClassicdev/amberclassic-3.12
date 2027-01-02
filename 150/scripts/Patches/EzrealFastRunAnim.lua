-- EzrealFastRunAnim (1.0.0.132 script): the buff stays on the server (ServerOnlyBuff150, BbBuffRuntime.SpellBuffAdd), and only Pulsefire (skin 5)
-- runs with Run2, the one skin whose 3.12 clips have it.
-- Riot's 3.11 and 3.12 servers never send the buff: in three replays Ezreal (skin 0) spends 2396 s above the 390 speed that adds it (1198 s of
-- them on 3.12.0.258), with no BuffAdd2 of it and no animation override, nor is the buff in any of the 23 games of 3.11 to 3.13 with him. The 3.12
-- client has no data for it: its icon was blank and its tooltip read "Spell Not Found". Pulsefire never goes above 390 in the one replay read, so
-- his override is the script's own, unproved.
Patches = {
  { Global = "ServerOnlyBuff150", Value = true, New = true },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBOverrideAnimation", Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "EzrealSkin312" } },
      { Function = BBIf, Params = { Src1Var = "EzrealSkin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched" } } },
    } },
}
