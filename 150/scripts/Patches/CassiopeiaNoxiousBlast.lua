-- NOT RETAIL. CassiopeiaNoxiousBlast (1.0.0.132 script): the buff stays on the server (ServerOnlyBuff150, BbBuffRuntime.SpellBuffAdd).
-- Riot's server never sent the buff the Noxious Blast placeholder carries: no BuffAdd2 of that name in the 1.0.0.150/151 replays
-- (150/replays: 128 casts of Noxious Blast), where each cast still sent its CassNoxiousSnakePlane and CassNoxious_tar effects.
-- Both effects go out with no target unit (target 0, unbound, 58 of 58 in the replays); the 132 script names "Target".
-- Mythic Cassiopeia (skin 3): the 150 stub also preloads greek_CassNoxiousSnakePlane_green / _red, whose files are in the 150 client. No
-- replay shows the skin: that they take the base pair's place for it is a choice.
-- The movement speed is Effect2 of the 3.12 spell data, which has its own on the Twisted Treeline (MapValues312.cs).
-- 3.12 effects, from the replays of 3.11: a glow on her with each cast of Q and R (216, two games).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MoveSpeedMod" }, Count = 1, Blocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Haste312", Effect = 2, SpellName = "CassiopeiaNoxiousBlast", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Haste312", Src1Value = 0, Src2Value = 100, DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", MathOp = MO_DIVIDE } },
  } },
  { Global = "ServerOnlyBuff150", Value = true, New = true },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "CassNoxiousSnakePlane_green.troy" }, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "CassiopeiaSkin" } },
    { Function = BBIf, Params = { Src1Var = "CassiopeiaSkin", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = "Matched", Set = { TargetObjectVar = "Nothing", EffectName = "greek_CassNoxiousSnakePlane_green.troy", EffectNameForOtherTeam = "greek_CassNoxiousSnakePlane_red.troy" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = "Matched", Set = { TargetObjectVar = "Nothing" } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "CassNoxious_tar.troy" }, Set = { TargetObjectVar = "Nothing" } },
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_castglow.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
