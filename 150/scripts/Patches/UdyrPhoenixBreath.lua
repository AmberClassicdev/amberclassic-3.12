-- NOT RETAIL. The breath scales with 45% of his ability power in 3.12 (Coefficient of UdyrPhoenixStance, patch notes V3.5).
-- 3.12 effects: the names are those the 3.12 file preloads; udyr_phoenix_hit on each unit burnt.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Count = 1, Set = { SpellDamageRatio = 0.45 } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "udyr_phoenix_hit.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
