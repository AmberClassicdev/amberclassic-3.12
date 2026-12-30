-- NOT RETAIL. OdinRecallImproved (1.0.0.132 script): teleportarrive.troy stays where the champion lands: no unit, the champion as its target, as in the
-- Crystal Scar replays (Recall.lua).
Patches = {
  { Global = "ChannelingSuccessStopBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "teleportarrive.troy" }, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Arrived312" } },
    { Function = "Matched", Set = { BindObjectVar = "Nothing", PosVar = "Arrived312", AtSpawnHeight312 = true } },
  } },
  -- Aether Wing Kayle (skin 6): KayleMetalWingRecall.lua.
  { Global = "ChannelingStartBuildingBlocks", Append = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Owner", DestVar = "Who312" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Who312", Value2 = "Kayle", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Wings", DestVarTable = "NextBuffVars", SrcValue = 4 } }, { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Internal, Duration = 3.9, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0, IsHiddenOnClient = true } } } } } },
  } },
  { Global = "ChannelingCancelStopBuildingBlocks", Append = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KayleMetalWingRecall", ResetDuration = 0 } },
  } },
}
