-- NOT RETAIL. VolibearQ, Rolling Thunder (Q) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The speed is Effect2 percent, by rank; the 132 script writes 45% at every rank.
-- 3.12 effects: the names are those the 3.12 file preloads; one on each forearm, 82 of each in the 3.12 replays, gone with the buff.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "SpeedMod" }, Count = 1,
    Blocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent312", Effect = 2, SpellName = "VolibearQ" } },
      { Function = BBMath, Params = { Src1Var = "Percent312", Src1Value = 0, Src2Value = 100, DestVar = "SpeedMod", DestVarTable = "NextBuffVars", MathOp = MO_DIVIDE } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "volibear_q_attack_buf_l.troy", Flags = 0, EffectIDVar = "ArmL312", EffectIDVarTable = "InstanceVars", BoneName = "L_Forarm_Armor", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "volibear_q_attack_buf_r.troy", Flags = 0, EffectIDVar = "ArmR312", EffectIDVarTable = "InstanceVars", BoneName = "R_Forarm_Armor", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "ArmL312", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "ArmR312", EffectIDVarTable = "InstanceVars" } },
  } },
}
