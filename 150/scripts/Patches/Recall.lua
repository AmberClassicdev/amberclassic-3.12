-- NOT RETAIL. Recall (1.0.0.132 script): TeleportHome.troy is taken down when the channel ends well too, as teleportarrive.troy is drawn. The 132
-- script does it for a cancelled channel only; Riot's server sent the removal with every finished recall of the 1.0.0.150/151 replays (1849
-- lives of 8.0 s, 2549 removals for 2609 effects; the rest are cut by the end of a recording or of a sight).
-- teleportarrive.troy stays where the champion lands: it goes out on no unit, with the champion as its target (1 896 of 1 896, 3.11 and 3.12),
-- at the height of the team's spawn object, not of the ground (map 1: 211.9 and 195.2, map 8: -268.3 and -234.8; no recall seen on maps 10 and 12).
Patches = {
  { Global = "ChannelingSuccessStopBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "teleportarrive.troy" }, Blocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "ParticleID", EffectIDVarTable = "InstanceVars" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Arrived312" } },
    { Function = "Matched", Set = { BindObjectVar = "Nothing", PosVar = "Arrived312", AtSpawnHeight312 = true } },
  } },
  -- Aether Wing Kayle (skin 6): KayleMetalWingRecall.lua.
  { Global = "ChannelingStartBuildingBlocks", Append = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Owner", DestVar = "Who312" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Who312", Value2 = "Kayle", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Wings", DestVarTable = "NextBuffVars", SrcValue = 1 } }, { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Internal, Duration = 7.9, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0, IsHiddenOnClient = true } } } } } },
  } },
  { Global = "ChannelingCancelStopBuildingBlocks", Append = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", ResetDuration = 0 } },
  } },
}
