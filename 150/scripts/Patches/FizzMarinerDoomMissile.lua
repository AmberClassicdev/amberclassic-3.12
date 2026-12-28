-- NOT RETAIL. FizzMarinerDoomMissile (1.0.0.132 script): the shark's ground splash is named "Fizz_SharkSplash_Ground.troy " with a trailing space.
-- The name stays as Riot sent it in 3.12 (hash 0x00120FE0, 11 of 11 in the 3.12 replays): the client finds no such file and
-- draws nothing.
-- The fish on the ground: the 1.0.0.132 script draws the orbit on the head bone; Riot's 150 server sent it with no bone (1.0.0.151 replay
-- 5944afbf, the one fish that missed; the ring keeps its head bone there, as here). Fisherman Fizz (skin 3) gets the lobster orbit that the
-- 150 stub preloads (Fizz_UltimateMissile_Orbit_Lobster.troybin; no replay shows that skin: a reconstruction, as in FizzMarinerDoomBomb).
-- The type of FizzMoveback in the 3.12 replays is Knockback (8 adds measured).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Fizz_UltimateMissile_Orbit.troy" }, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "FizzSkin150" } },
      { Function = BBIf, Params = { Src1Var = "FizzSkin150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { BoneName = "", EffectName = "Fizz_UltimateMissile_Orbit_Lobster.troy",
            EffectNameForOtherTeam = "Fizz_UltimateMissile_Orbit_Lobster.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = "Matched", Set = { BoneName = "" } },
      } },
    } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "FizzMoveback", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
}
