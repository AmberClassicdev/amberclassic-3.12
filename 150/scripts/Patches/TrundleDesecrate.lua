-- NOT RETAIL. TrundleDesecrate (1.0.0.132 script: Contaminate) with the 3.12 numbers of Frozen Domain (Effect2 and Effect3, patch notes V3.6). See TrundleDesecrateBuffs.
-- 3.12 effects: the names are those the 3.12 file preloads; the only effects the 3.12 file preloads for these creates. Not seen in a replay (no 3.12 replay of the champion with this spell).
-- Riot's 3.11 server (one game, 71 Chomps, 14 Subjugates): trundle_w_ground on the ground where the domain falls (3 of the 3 casts seen), and removed with it
-- (another 3.11 game: 36 of 37, 8.0 to 8.2 s later).
-- The marker the domain stands on is invulnerable, and the 9999 its last hook deals to itself never ended it: one invisible unit was left in the game for each
-- cast. The hit is DAMAGESOURCE_INTERNALRAW, the kind ExpirationTimer ends such a marker with, which passes the marker's own invulnerability.
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBApplyDamage", Count = 1, Set = { SourceDamageType = DAMAGESOURCE_INTERNALRAW } },
  -- The bonus is renewed for 0.25 s (3.11 replays, 44 of 49).
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TrundleDesecrateBuffs" }, Count = 1, Set = { Duration = 0.25 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "SelfASMod" }, Count = 1, Set = { SrcValueByLevel = { 0.2, 0.35, 0.5, 0.65, 0.8 } } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "CCReduc" }, Count = 1, Set = { DestVar = "HealingBonus", SrcValueByLevel = { 0.08, 0.11, 0.14, 0.17, 0.2 } } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "trundledesecrate_green.troy" }, Count = 1, Blocks = {
    { Function = "Matched", Set = { EffectName = "trundle_w_green_ring.troy", EffectNameForOtherTeam = "trundle_w_red_ring.troy" } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "trundle_w_ground.troy", Flags = 0, EffectIDVar = "Ground312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", PosVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Ground312", EffectIDVarTable = "InstanceVars" } },
  } },
}
