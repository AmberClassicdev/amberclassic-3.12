-- NOT RETAIL. LeblancSoulShackle (1.0.0.132 script, LeBlanc's Ethereal Chains). The chain starts at LeBlanc's chest bone on Riot's 150 server
-- (1.0.0.151 replays: 21 of 21), at her spine in the 132 script. The copy made by Mimic (LeblancSoulShackleM) kept the spine (3 of 3).
-- 3.12 effects: the names are those the 3.12 file preloads; leblanc_shackle_indicator on the victim, 33 in the 3.12 replays, gone with the buff.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "leBlanc_shackle_chain_beam.troy" },
    Set = { TargetBoneName = "C_BUFFBONE_GLB_CHEST_LOC" } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "leblanc_shackle_indicator.troy", Flags = 0, EffectIDVar = "Indicator312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Indicator312", EffectIDVarTable = "InstanceVars" } },
  } },
}
