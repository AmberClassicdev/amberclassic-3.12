-- NOT RETAIL. The Tiger Strike in 3.12 (patch notes V3.6): 30/80/130/180/230 (+1.2/1.3/1.4/1.5/1.6 of his attack damage) over 2 seconds, four hits, physical
-- (UdyrTigerPunchBleed). Checked against a 3.12 replay at rank 1: four hits of 17.54 beside attacks of 42.90.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): one light on each hand in place of the two on the fingers.
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TAD" }, Count = 1, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "Ratio", SrcValueByLevel = { 1.2, 1.3, 1.4, 1.5, 1.6 } } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TAD" }, Count = 1, Set = { Src2Var = "Ratio", Src2Value = 0 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Udyr_Tiger_buf.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBGetSlotSpellInfo, Params = { DestVar = "SpiritLevel", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } }, { Function = BBIf, Params = { Src1Var = "SpiritLevel", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_tiger_shred_buf_max_r.troy", Flags = 0, EffectIDVar = "Claws3121", EffectIDVarTable = "InstanceVars", BoneName = "R_hand", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_tiger_shred_buf_max_r.troy", Flags = 0, EffectIDVar = "Claws3122", EffectIDVarTable = "InstanceVars", BoneName = "L_hand", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } }, { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_tiger_shred_buf_r.troy", Flags = 0, EffectIDVar = "Claws3121", EffectIDVarTable = "InstanceVars", BoneName = "R_hand", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_tiger_shred_buf_r.troy", Flags = 0, EffectIDVar = "Claws3122", EffectIDVarTable = "InstanceVars", BoneName = "L_hand", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Udyr_Tiger_buf_R.troy" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Claws3121", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Claws3122", EffectIDVarTable = "InstanceVars" } },
  } },
}
