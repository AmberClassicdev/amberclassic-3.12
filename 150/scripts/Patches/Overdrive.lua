-- NOT RETAIL. Overdrive (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: skin 7 (blitzcrank_skin08) adds its light on the head and closes its visor (44 of 44).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 7, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBPlayAnimation, Params = { AnimationName = "Visor", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "overdrive_buf_blitcrank_skin08.troy", Flags = 0, EffectIDVar = "Head312", EffectIDVarTable = "InstanceVars", BoneName = "Buffbone_Cstm_Head", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Head312", EffectIDVarTable = "InstanceVars" } },
  } },
}
