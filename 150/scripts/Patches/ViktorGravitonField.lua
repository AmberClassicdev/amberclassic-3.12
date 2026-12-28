-- NOT RETAIL. ViktorGravitonField (1.0.0.132 script: Viktor's W) with the 1.0.0.133 change "Activation time reduced to 0.25 seconds from 0.5"
-- (Viktor's patch history on the League of Legends wiki, V1.0.0.133; the wiki's October 2012 page lists "Activation Time 0.25"). In the 132
-- script the field first acts on its first 0.5 s tick (BBExecutePeriodically, not immediately); the field's clock now starts 0.25 s back, so the
-- first slow lands 0.25 s after the cast and the stacks still come every 0.5 s. Reading "activation" as that first tick is this file's choice.
-- 1.0.0.136, same page: "Fixed a bug where it disappeared when Viktor died": the field's buff on Viktor now persists through death.
-- The slow comes at the cast and every 0.25 seconds for 0.3 seconds; the charges of the stun still come every 0.5 seconds (3.12 replays).
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 0.25, DestVar = "DamageManaTimer", DestVarTable = "InstanceVars",
      MathOp = MO_SUBTRACT } },
  } },
  -- The 1.0.0.150 release's own stub of this script sets NonDispellable = true; the 1.0.0.132 script has no such global.
  { Global = "NonDispellable", Value = true, New = true },
  -- The field is bound to and aimed at nothing on Riot's server (1.0.0.148 game, 26 of 26); the 132 script aims it at the cast's target, Viktor.
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Viktor_Catalyst_green.troy" },
    Set = { TargetObjectVar = "Nothing" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Viktor_Catalyst_Fullmachine_green.troy" },
    Set = { TargetObjectVar = "Nothing" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Viktor_Catalyst_Prototype_green.troy" },
    Set = { TargetObjectVar = "Nothing" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "SlowPos312", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
    { Function = BBSetVarInTable, Params = { DestVar = "MovementSpeedMod", DestVarTable = "NextBuffVars", SrcValueByLevel = { -0.28, -0.32, -0.36, -0.4, -0.44 } } },
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "SlowTimer312", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "SlowPos312", Range = 325, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "ViktorGravitonFieldDebuffSlow", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0.3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      } },
    } },
  } },
}
