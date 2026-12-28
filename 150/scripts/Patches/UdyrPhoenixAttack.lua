-- NOT RETAIL. The breath comes when the count is at 3 and sets it to 1; every other attack adds 1 (see UdyrPhoenixStance).
-- 3.12 effects: the names are those the 3.12 file preloads; udyr_phoenixbreath_cas is bound to nothing and turned to a point 200 in front of him (3 of 3 in the 3.12 replays);
-- the 3.12 client no longer has PhoenixBreath_cas.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): a sound with the breath.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "Count" }, Count = 1, Blocks = {
    } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Count" }, Count = 1, Set = { SrcValue = 1 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Value2 = 3 }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 1, DestVar = "Count", DestVarTable = "CharVars", MathOp = MO_ADD } } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Append = { { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "UdyrPhoenixStance", Counter = 0, CounterVar = "Count", CounterVarTable = "CharVars" } } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "PhoenixBreath_cas.troy" }, Count = 1, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "UdyrPos312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 200, OffsetAngle = 0, PositionVar = "BreathPos312" } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "udyr_phoenixbreath_cas.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_BuffBone_Glb_Layout_Loc", TargetObjectVar = "Nothing", PosVar = "UdyrPos312", TargetPosVar = "BreathPos312", OrientTowardsVar = "BreathPos312", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellCast", Count = 1, Before = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spiritguard_audio_phoenixbreathattack.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}
