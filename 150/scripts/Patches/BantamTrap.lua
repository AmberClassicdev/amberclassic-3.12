-- NOT RETAIL. BantamTrap (1.0.0.132 script) with Panda Teemo's mushroom (skin 7, PandaTeemo, a skin of 1.0.0.133-150). The 1.0.0.150 stub
-- preloads teemo_panda_shroommine.troy beside ShroomMine.troy; Riot's server sends a skin's variant itself (Shadow Shyvana and Underworld
-- Twisted Fate in the 1.0.0.150/151 replays). The 132 script already reads the mushroom's skin into InstanceVars.TeemoSkinID when the trap
-- arms (its own fade for skins 4 and 5): the burst takes the panda variant when that skin is 7. No replay shows this skin (choice).
-- The mushroom lives Effect5 minutes of the 3.12 spell data: 10, and 3 on The Crystal Scar and the Twisted Treeline (MapValues312.cs).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 600 }, Count = 2, Before = {
    { Function = BBGetSpellEffect, Params = { DestVar = "TrapMinutes312", Effect = 5, SpellName = "BantamTrap" } },
    { Function = BBMath, Params = { Src1Var = "TrapMinutes312", Src1Value = 0, Src2Value = 60, DestVar = "TrapSeconds312", MathOp = MO_MULTIPLY } },
  }, Set = { Duration = 0, DurationVar = "TrapSeconds312" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "ShroomMine.troy" }, Blocks = {
      { Function = BBIf, Params = { Src1Var = "TeemoSkinID", Src1VarTable = "InstanceVars", Value2 = 7, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "teemo_panda_shroommine.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
}
