-- NOT RETAIL. GlacialStorm, Anivia's R (1.0.0.132 script): the storm goes out with no target unit, as Riot's server sent it
-- (cryo_storm_green_team.troy: target 0, unbound, 41 of 41 in the 150/151 replays).
-- the 3.12 file of the script sets DoesntTriggerSpellCasts (Sheen, Tear of the Goddess and the like do not count this cast).
-- The slow: the storm's start and its half-second damage put on 2 s (nine 3.11 and 3.12 replays: 1 025 of 2 s, 239 renewed after a Q), the pass
-- between them 1 s, which a longer one outlives (BbBuffRuntime). The 132 script gives 1 s everywhere. No patch note gives the 2 s.
Patches = {
  { Global = "DoesntTriggerSpellCasts", Value = true },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "cryo_storm_green_team.troy" }, Set = { TargetObjectVar = "Nothing" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Chilled" }, Set = { Duration = 2 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TimeBetweenExecutions = 0.5 }, Blocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "DamageManaTimer", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
      { Function = BBGetPAROrHealth, Params = { DestVar = "CurMana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
      { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
      { Function = BBIf, Params = { Src1Var = "ManaCost", Src1VarTable = "InstanceVars", Src2Var = "CurMana", CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "ManaCost", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = -1, DestVar = "NegMana", MathOp = MO_MULTIPLY } },
        { Function = BBIncPAR, Params = { TargetVar = "Owner", PARType = PAR_MANA, Delta = 0, DeltaVar = "NegMana" } },
      } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "TargetPos", Range = 400, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Unit", Damage = 0, DamageVar = "DamagePerLevel", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0.125, PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        { Function = BBSetVarInTable, Params = { DestVar = "AttackSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.2 } },
        { Function = BBSetVarInTable, Params = { DestVar = "MovementSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.2 } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "Chilled", BuffAddType = BUFF_STACKS_AND_OVERLAPS, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 100, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
