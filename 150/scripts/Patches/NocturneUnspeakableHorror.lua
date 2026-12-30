-- NOT RETAIL. NocturneUnspeakableHorror (1.0.0.132 script). The two tethers reach the victim's chest bone on Riot's 150 server (1.0.0.151 replays:
-- 33 of 33 per hand), its spine in the 132 script.
-- 3.12: Eternum Nocturne (skin 5) has his own mark and counter, preloaded by the 3.12 stub beside the base one; and a flash on the
-- victim as long as the tether holds (3.11 replay 811430c5: 20 of 20).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneUnspeakableHorror_beam.troy" },
    Set = { TargetBoneName = "C_BUFFBONE_GLB_CHEST_LOC" }, Count = 2 },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneUnspeakableHorror_tar.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_unspeakablehorror_tar.troy" } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "nocturne_cyber_e_tar_skin_flash.troy", Flags = 0, EffectIDVar = "Flash312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneUnspeakableHorror_counter.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_unspeakablehorror_counter.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = { { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Flash312", EffectIDVarTable = "InstanceVars" } } } },
}
