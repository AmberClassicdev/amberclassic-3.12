-- NOT RETAIL. CharScriptAshe (1.0.0.132 script): the 1.0.0.150 stub also preloads AsheRunSpeed, her faster runs (Spells/AsheRunSpeed.lua).
-- Focus in 3.12 (patch notes V3.8, V3.10 and the 3.12 tooltip): 3 seconds after her last attack Ashe gains Focus every second, 4 to 8 by level, the first
-- time with her critical strike chance (in percent) on top; at 100 the stacks turn into AsheCritChanceReady and her next attack is a critical strike.
-- Patch notes V3.02: an attack on a ward does not use it. 3.12 replays: AsheCritChance (type 1, 25000 s) counts 4, 8, 12...; an attack only pauses the
-- count; the ready buff goes with the attack that used it (147 of 147), and an attack on a turret, an inhibitor or the nexus stops the count without using
-- it (0 of 42). Death empties the count, which starts again while she is dead: 85 of 85 deaths in the 3.11 to 3.13 replays, ready as she
-- respawns when the wait is long enough. BowMasterFocusDisplay is no longer added. The attack counts from its launch here.
Patches = {
  -- ArchersMark is hidden from the buff bar (3.12 replays, 1 of 1).
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ArchersMark" }, Count = 1, Set = { IsHiddenOnClient = true } },
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AsheRunSpeed", BuffAddType = BUFF_REPLACE_EXISTING,
        StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars",
        TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Function = "BBIncStat", Where = { DeltaVar = "CritToAdd" }, Count = 1, Blocks = {
    } },
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Function = "BBMath", Where = { DestVar = "CritToAdd" }, Count = 1, Blocks = {
    } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TrackTimeVar = "LastCrit" }, Count = 1, Blocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastFocusTime", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
      { Function = BBGetTime, Params = { DestVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "LastAttackTime", Src2Value = 0, Src2VarTable = "CharVars", DestVar = "SinceAttack", MathOp = MO_SUBTRACT } },
      { Function = BBIf, Params = { Src1Var = "SinceAttack", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "AsheCritChanceReady" }, SubBlocks = {
      { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Gain", SrcValueByLevel = { 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 7, 8, 8, 8 } } },
      { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Count", TargetVar = "Owner", CasterVar = "Owner", BuffName = "AsheCritChance" } },
      { Function = BBIf, Params = { Src1Var = "Count", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Owner", DestVar = "Crit" } },
      { Function = BBMath, Params = { Src1Var = "Crit", Src1Value = 0, Src2Value = 100, DestVar = "Crit", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Var = "Crit", Src2Value = 0, DestVar = "Gain", MathOp = MO_ADD } },
    } },
      { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src2Var = "Gain", Src2Value = 0, DestVar = "Total", MathOp = MO_ADD } },
      { Function = BBIf, Params = { Src1Var = "Total", Value2 = 100, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "AsheCritChance" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AsheCritChanceReady", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
      { Function = BBElse, Params = {  }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AsheCritChance", BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 100, NumberOfStacks = 0, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, NumberOfStacksVar = "Gain" } },
    } },
    } },
    } },
    } },
  } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "BowMasterFocusDisplay" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "LastAttackTime", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
  { Global = "CharOnLaunchAttackBuildingBlocks", New = true, Value = {
    { Function = BBGetTime, Params = { DestVar = "LastAttackTime", DestVarTable = "CharVars" } },
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "TargetSkin" } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "TargetSkin", SrcValue = "SightWard" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "TargetSkin", SrcValue = "SightWard" } },
    } },
    { Function = BBIf, Params = { Src1Var = "TargetSkin", Value2 = "SightWard", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "TargetSkin", Value2 = "VisionWard", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "AsheCritChanceReady" } },
    } },
    } },
  } },
}
