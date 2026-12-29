-- NOT RETAIL. TrundleQ (1.0.0.132 script) with the 3.12 slow: patch notes V3.6, "Now slows target by 75% for 0.1 seconds on hit" (TrundleQSlow). The numbers are rows (BbScriptOverrides.Line312.cs).
-- 3.12 effects: the names are those the 3.12 file preloads; the only effects the 3.12 file preloads for these creates. Not seen in a replay (no 3.12 replay of the champion with this spell).
-- Riot's 3.11 server (one game, 71 Chomps, 14 Subjugates): as the bite lands (66 and 66), beside trundle_q_buff, and removed with it (62 of 69).
-- 3.12: Rabid Bite is a Shred, and its slow is sent with 0.3 s (61 and 71 casts in the replays of 3.11).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TrundleQDebuff" }, Count = 1, Before = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "TrundleQSlow", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0.3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TrundleQ_buf.troy" }, Count = 1, Set = { EffectName = "trundle_q_buff.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Append = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Attacker", EffectName = "trundle_q_bite_tar.troy", Flags = 0, EffectIDVar = "Bite", BoneName = "head", TargetObjectVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TrundleQDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "OnBuffActivateBuildingBlocks", Append = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundle_q_buff_end.troy", Flags = 0, EffectIDVar = "BiteEnd", EffectIDVarTable = "InstanceVars", BoneName = "Cstm_Buffbone_Weapon_3", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "BiteEnd", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars" } },
  } },
}
