-- NOT RETAIL. AstralBlessing (1.0.0.132 script, Soraka's W). 1.0.0.150 draws the blessing's torch from its script, not shipped: Riot's server sent
-- soraka_astralBless_buf.troy bound to the ally with flag 0x100, the holder's resource bound to the effect (1.0.0.150/151 replays: 340 of 340,
-- flags 0x120). Server torch taken over as in DarkBindingMissile.lua.
-- 3.12: Celestine Soraka (skin 3, mesh Soraka_cleric) has her own torch, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "AutoBuffActivateEffect", Value = "" },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
      { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "soraka_cleric_astralbless_buf.troy", Flags = 0, EffectIDVar = "BlessTorch150",
        EffectIDVarTable = "InstanceVars", BindFlexToOwnerPAR = true, SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "soraka_astralBless_buf.troy", Flags = 0, EffectIDVar = "BlessTorch150",
        EffectIDVarTable = "InstanceVars", BindFlexToOwnerPAR = true, SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "BlessTorch150", EffectIDVarTable = "InstanceVars" } },
  } },
}
