-- NOT RETAIL: written for Amberline (150/scripts/README.md). Get Excited!: a champion or a turret she damaged less than 3 s ago is marked;
-- its death gives her JinxPassiveKill.
PersistsThroughDeath = true
BuffOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "JinxPassiveKillMarker",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "JinxPassiveKillMarker",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
-- The rocket of Super Mega Death Rocket! gets 500 more units a second 0.75 s after it leaves (S2C_ChangeMissileSpeed in 27 launches of four
-- 3.12 games, 500 and 0.75 each time).
BuffOnLaunchMissileBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "JinxRocket", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBChangeMissileSpeed312, Params = { OwnerVar = "Owner", SpellName = "JinxR", Speed = 500, Delay = 0.75 } },
    { Function = BBSetVarInTable, Params = { DestVar = "JinxRocket", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "JinxFlying", DestVarTable = "CharVars", SrcVar = "missileId" } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 0.75, DestVar = "JinxBoostAt", DestVarTable = "CharVars",
        MathOp = MO_ADD } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "JinxBoostAt", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "JinxBoostAt", Src2VarTable = "CharVars",
        CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "JinxBoostAt", DestVarTable = "CharVars", SrcValue = -1 } },
      { Function = BBMissileEffect312, Params = { EffectName = "Jinx_R_Booster.troy", MissileIDVar = "JinxFlying",
          MissileIDVarTable = "CharVars", BoneName = "Root", OnTarget = true, EffectIDVar = "JinxBooster",
          EffectIDVarTable = "CharVars" } },
    } },
  } },
  -- The booster goes one frame after a rocket hits, be it a later rocket (27 of 27 in 3.12 and 3.13); one that hits nobody keeps it.
  { Function = BBIf, Params = { Src1Var = "JinxRocketHit", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "JinxRocketHit", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "JinxBoostAt", DestVarTable = "CharVars", SrcValue = -1 } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "JinxBooster", EffectIDVarTable = "CharVars" } },
    { Function = BBSetVarInTable, Params = { DestVar = "JinxBooster", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
}
