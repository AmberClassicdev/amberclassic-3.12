-- NOT RETAIL. SoulShackles (1.0.0.132 script). Blackthorn Morgana (skin 4, a skin of 1.0.0.133-150): the 1.0.0.150 stub preloads
-- morgana_blackthorn_soulshackle_buf/_tar beside the base ones, and Riot's server sent the variants in place of them for that skin
-- (1.0.0.151 replay 7a320c51: 9 Morgana_Blackthorn_SoulShackle_buf, 9 _tar, 9 SoulShackle_beam, no SoulShackle_buf or SoulShackle_tar).
-- Server torches taken over as in DarkBindingMissile.lua; the beam has no variant and stays, from Morgana's chest bone
-- (1.0.0.150/151 replays: 75 of 75) where the 132 script names her spine.
Patches = {
  -- 3.12: skin 5 has its own chain, and its own burst on the unit that stays to the end (4 chains, 3 bursts in a replay of 3.11).
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "SoulShackle_beam.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "MorganaSkin150" } },
    { Function = BBIf, Params = { Src1Var = "MorganaSkin150", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = "Matched", Set = { EffectName = "morgana_skin06_r_mis.troy", TargetBoneName = "C_BUFFBONE_GLB_CHEST_LOC" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched", Set = { TargetBoneName = "C_BUFFBONE_GLB_CHEST_LOC" } } } },
  } },
  -- The 3.12 stub preloads three bursts, soulshackle_tar_explode, morgana_blackthorn_soulshackle_tar_explode and skin 5's (the 1.0.0.150 stub none): the
  -- other skins get theirs at the same moment. Read from the client; the replays of 3.11 and 3.12 hold only skin 5.
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBApplyStun", Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "MorganaSkin150" } },
    { Function = BBIf, Params = { Src1Var = "MorganaSkin150", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "morgana_skin06_r_tar_explode.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElseIf, Params = { Src1Var = "MorganaSkin150", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "morgana_blackthorn_soulshackle_tar_explode.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "soulshackle_tar_explode.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
  { Global = "AutoBuffActivateEffect", Value = "" },
  { Global = "AutoBuffActivateEffect2", Value = "" },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "MorganaSkin150" } },
    { Function = BBIf, Params = { Src1Var = "MorganaSkin150", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Morgana_Blackthorn_SoulShackle_buf.troy", Flags = 0, EffectIDVar = "SkinTorch150_1", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Morgana_Blackthorn_SoulShackle_tar.troy", Flags = 0, EffectIDVar = "SkinTorch150_2", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
    -- 3.12: skin 5 (morgana_skin06), replay of 3.11 (8f739a82).
    { Function = BBElseIf, Params = { Src1Var = "MorganaSkin150", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "morgana_skin06_r_tar_timer.troy", Flags = 0, EffectIDVar = "SkinTorch150_2", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "SoulShackle_buf.troy", Flags = 0, EffectIDVar = "SkinTorch150_1", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "SoulShackle_tar.troy", Flags = 0, EffectIDVar = "SkinTorch150_2", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "SkinTorch150_1", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "SkinTorch150_2", EffectIDVarTable = "InstanceVars" } },
  } },
}
