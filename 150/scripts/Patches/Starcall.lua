-- NOT RETAIL. Starcall (1.0.0.132 script, Soraka's Q). 1.0.0.150 moved the falling star from the record (HaveHitEffect 0) to its script, not
-- shipped: Riot's server drew it bound to the unit hit, with no target unit (1.0.0.150/151 replays: 1222 of 1222, flags 0x20). The engine's pass
-- does not repeat it.
-- 3.12: Celestine Soraka (skin 3, mesh Soraka_cleric) has her own star, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Append = {
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
      { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "soraka_cleric_starcall_tar.troy", Flags = 0, SpecificUnitOnlyVar = "Owner",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "Starcall_tar.troy", Flags = 0, SpecificUnitOnlyVar = "Owner",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
    } },
}
