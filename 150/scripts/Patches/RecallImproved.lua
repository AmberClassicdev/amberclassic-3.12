-- NOT RETAIL. RecallImproved (1.0.0.132 script, 7 s channel): its Recall buff lasts 6.9 s, as Riot's server announced it (409 of 411 in the
-- 1.0.0.150/151 replays); the 132 script gives the 7.9 s of the plain recall. TeleportHomeImproved.troy stays without a removal on success, as
-- there (122 removals for 441 effects, all of cancelled channels).
-- teleportarrive.troy stays where the champion lands: no unit, the champion as its target (Recall.lua).
Patches = {
  { Global = "ChannelingSuccessStopBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "teleportarrive.troy" }, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Arrived312" } },
    { Function = "Matched", Set = { BindObjectVar = "Nothing", PosVar = "Arrived312", AtSpawnHeight312 = true } },
  } },
  { Global = "ChannelingStartBuildingBlocks", Function = "BBSpellBuffAdd", Set = { Duration = 6.9 } },
  -- Aether Wing Kayle (skin 6): KayleMetalWingRecall.lua.
  { Global = "ChannelingStartBuildingBlocks", Append = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Owner", DestVar = "Who312" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Who312", Value2 = "Kayle", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Wings", DestVarTable = "NextBuffVars", SrcValue = 2 } }, { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Internal, Duration = 6.9, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0, IsHiddenOnClient = true } } } } } },
  } },
  { Global = "ChannelingCancelStopBuildingBlocks", Append = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", ResetDuration = 0 } },
  } },
}
