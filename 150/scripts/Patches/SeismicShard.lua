-- NOT RETAIL. SeismicShard (1.0.0.132 script). Glacial Malphite (skin 5, a skin of 1.0.0.133-150): the 1.0.0.150 stub preloads
-- seismicshard_tar_glacial, and Riot's server sent it on the target, bound to it with no bone, in its own packet (1.0.0.151 replay 707c7a20:
-- 18; 1.0.0.152 replay 4a5e7a61, skin 5 only: 36). The spell record's own hit effects (SeismicShard_tar, BloodSlash) came with it in 11 of
-- the 31 shards of 4a5e7a61 and all 15 of 707c7a20 that carry the variant, with no rule found for the rest: they stay as they are (a choice).
-- 3.12: SeismicShard_tar on the target too, beside the one of the spell record (196 with flags 0x20 or 0x10 in the 3.12 replays).
-- 3.12 replays: the speed Malphite takes is this script's own buff on him, 4 s, with every slow that lands (96 of 96) and not when the target takes
-- no slow (2 of 2, a monster that cannot be slowed); the 3.11 ones have no such buff. A target killed by the shard still gives it (1.0.0.138 note; not in a replay).
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", New = true, Value = {
    { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", DeltaVar = "Taken", DeltaVarTable = "InstanceVars", Delta = 0 } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Count = 1, Before = {
    { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Target", DestVar = "TargetSpeed" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Share", SrcValueByLevel = { 0.14, 0.17, 0.2, 0.23, 0.26 } } },
    { Function = BBMath, Params = { Src1Var = "TargetSpeed", Src2Var = "Share", Src1Value = 0, Src2Value = 0, DestVar = "Taken", DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_DEAD }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = true } } } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Attacker", BuffName = "SeismicShardBuff" }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = true } } } },
    { Function = BBIf, Params = { Src1Var = "Lands", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "SeismicShard", BuffAddType = BUFF_REPLACE_EXISTING,
        StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars",
        TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "MalphiteSkin150" } },
    { Function = BBIf, Params = { Src1Var = "MalphiteSkin150", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "SeismicShard_tar_Glacial.troy", Flags = 0,
          EffectIDVar = "GlacialShard150", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "SeismicShard_tar.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}
