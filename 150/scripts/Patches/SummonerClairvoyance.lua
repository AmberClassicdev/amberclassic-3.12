-- NOT RETAIL. SummonerClairvoyance (1.0.0.132 script) at its 3.12 figures. PersistsThroughDeath is a global of the release's own stub
--   (patch notes V1.0.0.136: "Fixed a bug where Clairvoyance would disappear if the caster died").
-- Patch notes V1.0.0.152, Summoner Spells: "Duration increased to 5 seconds from 4", "Cooldown reduced to 60 seconds from 70", "Radius
--   reduced to 1200 from 1400", "Summoner's Insight now maintains sight on units revealed by Clairvoyance for 5 seconds instead of
--   extending the duration by 2 seconds".
-- Reconstruction: with the mastery, each enemy champion in sight inside the circle gets SummonerClairvoyanceSight for 5 seconds, renewed
--   while the circle lasts (4 times a second). The 1.0.0.132 script looks for Mastermind's share outside AvatarVars and never finds it; the
--   3.12 text of mastery 722 covers every summoner spell. No replay shows the spell.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 70 }, Set = { SrcValue = 60 } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBMath", Where = { DestVar = "BaseCooldown", Src1Value = 70 }, Set = { Src1Value = 60 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBIf", Where = { Src1Var = "SummonerCooldownBonus" }, Set = { Src1VarTable = "AvatarVars" } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBIf", Where = { Src1Var = "SummonerCooldownBonus" }, Set = { Src1VarTable = "AvatarVars" } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Duration", SrcValue = 4 }, Set = { SrcValue = 5 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { DestVar = "Duration", Src1Value = 2 }, Set = { Src1Value = 0 } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Duration", SrcValue = 4 }, Set = { SrcValue = 5 } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "Duration", Src1Value = 2 }, Set = { Src1Value = 0 } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBAddPosPerceptionBubble", Where = { Radius = 1400 }, Set = { Radius = 1200 }, Before = {
      { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", DestVarTable = "NextBuffVars", SrcVar = "TargetPos" } },
    } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastSight", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
        { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "TargetPos", Range = 1200, Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
          { Function = BBCanSeeTarget, Params = { ViewerVar = "Owner", TargetVar = "Unit", ResultVar = "CanSee" } },
          { Function = BBIf, Params = { Src1Var = "CanSee", CompareOp = CO_EQUAL, Value2 = true }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SummonerClairvoyanceSight", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
          } },
        } },
      } },
    } },
  } },
}
