-- NOT RETAIL. The breath scales with 45% of his ability power in 3.12 (Coefficient of UdyrPhoenixStance, patch notes V3.5).
-- 3.12 effects: the names are those the 3.12 file preloads; udyr_phoenix_hit on each unit burnt, beside the one the engine
-- draws from the record (329 pairs in the 3.11 to 3.13 replays); Spirit Guard Udyr (skin 3) has udyr_spirit_phoenix_firebreathe_tar instead (74 of 74, 3.11).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Count = 1, Set = { SpellDamageRatio = 0.45 } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "udyr_spirit_phoenix_firebreathe_tar.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, SendsCaster = true } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "udyr_phoenix_hit.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, SendsCaster = true } } } },
  } },
}
