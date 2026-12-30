-- NOT RETAIL. TrundleQ (1.0.0.132 script) with the numbers of 3.12, which are rows (BbScriptOverrides.Line312.cs). The slow is in TrundleTrollSmash.
-- 3.12 effects: the names are those the 3.12 file preloads; the only effects the 3.12 file preloads for these creates. Not seen in a replay (no 3.12 replay of the champion with this spell).
-- Riot's 3.11 server (one game, 71 Chomps, 14 Subjugates): as the bite lands (66 and 66), beside trundle_q_buff, and removed with it (62 of 69).
-- 3.11 server: trundle_q_buff twice, on the two bones of his club (69 and 69); the bone the 132 script names is not in his skeletons.
-- 3.12: Rabid Bite is a Shred (61 casts in the replays of 3.11).
-- 3.11 server: the bite is his attack (TrundleTrollSmash), which the client animates: no lunge and no animation sent (0 of 69). It spends TrundleTrollSmash
-- as it lands. A turret, an inhibitor or the nexus is bitten too (3 of 3), with the damage and the plain hit effect only: no debuff, no TrundleQ.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "HitResult" }, Count = 1, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 1 } },
    } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "UnlockAnimation" }, Count = 1, Blocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "TrundleTrollSmash" } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TrundleQ_buf.troy" }, Count = 1, Blocks = {
      { Function = "Matched", Set = { EffectName = "trundle_q_buff.troy", BoneName = "Cstm_Buffbone_Weapon_1" } },
      { Function = "Matched", Set = { EffectName = "trundle_q_buff.troy", BoneName = "Cstm_Buffbone_Weapon_2", EffectIDVar = "Bite312" } },
    } },
  { Global = "TargetExecuteBuildingBlocks", Append = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Attacker", EffectName = "trundle_q_bite_tar.troy", Flags = 0, EffectIDVar = "Bite", BoneName = "head", TargetObjectVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TrundleQDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "OnBuffActivateBuildingBlocks", Append = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundle_q_buff_end.troy", Flags = 0, EffectIDVar = "BiteEnd", EffectIDVarTable = "InstanceVars", BoneName = "Cstm_Buffbone_Weapon_3", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Bite312", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "BiteEnd", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars" } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TrundleQDebuff" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Struct312", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMove", Where = { UnitVar = "Attacker" }, Count = 1, Blocks = {} },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBPlayAnimation", Where = { TargetVar = "Attacker" }, Count = 2, Blocks = {} },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "trundle_q_bite_tar.troy" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Struct312", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
}
