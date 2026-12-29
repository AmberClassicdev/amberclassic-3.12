-- NOT RETAIL, Reconstruction (3.12, Twisted Treeline): the client ships Spells/TT_RelicHeal.luaobj without its blocks (its names and texture
-- below, odin_healthpackheal.troy and summoner_mana.troy). The blocks are the 1.0.0.132 OdinShieldRelicBuffHeal's. Amounts: LoL wiki, page
-- Ghost Relic: 94 to 315 health and 90 to 328 mana by level, 25 energy, 10 fury. Riot's notes of V1.0.0.154, which put the relic in the place of the
-- speed shrine: "replenishes 94-315 health and a small amount of your ability resource", "also grants a brief speed boost", "spawns at 1:55 and
-- respawns every 90 seconds". The mana, energy and fury amounts are the page's alone, undated: not confirmed for 3.12.
BuffTextureName = "JarvanIV_GoldenAegis.dds"
BuffName = "OdinShieldRelic"
OnBuffActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "HealAmount", SrcValueByLevel = { 94, 107, 120, 133, 146, 159, 172, 185, 198, 211, 224, 237, 250, 263, 276, 289, 302, 315 } } },
  { Function = BBSetVarInTable, Params = { DestVar = "ManaAmount", SrcValueByLevel = { 90, 104, 118, 132, 146, 160, 174, 188, 202, 216, 230, 244, 258, 272, 286, 300, 314, 328 } } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "ManaAmount" } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 25, PARType = PAR_ENERGY } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 10, PARType = PAR_BATTLEFURY } },
  { Function = BBIncHealth, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "HealAmount", HealerVar = "Owner" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Odin_HealthPackHeal.troy", Flags = 0, EffectIDVar = "asdf",
    TargetObjectVar = "Owner", BoneName = "root", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
    FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Summoner_Mana.troy", Flags = 0, EffectIDVar = "asdf",
    TargetObjectVar = "Owner", BoneName = "root", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
    FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "TT_RelicHeal" } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "odin_healthpackheal.troy" } },
  { Function = BBPreloadSpell, Params = { Name = "root" } },
  { Function = BBPreloadParticle, Params = { Name = "summoner_mana.troy" } },
}
