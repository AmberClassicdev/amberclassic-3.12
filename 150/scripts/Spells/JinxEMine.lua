-- NOT RETAIL: written for Amberline (150/scripts/README.md). A chomper, 5 s. Armed 0.5 s after it lands (Riot: Idle1 after 0.48 s, the
-- ready effect after 0.52), it bites the first enemy champion that comes within 110 units (Riot: 22 to 112 between the centres, 55 bites):
-- JinxEMineSnare. When it bites or its time is up it bursts: JinxEFireBurn on the enemies within 215 (Riot: most hits within 220, unit size
-- included; approximate). A champion bitten by one chomper, shield or not, does not set off another (wiki, October 2013).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Level", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Stage", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Bit", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Wait1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_E_Mine_Idle_Green.troy", BindObjectVar = "Owner",
      EffectNameForOtherTeam = "Jinx_E_Mine_Idle_Red.troy", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Idle",
      EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Stage", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.47, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stage", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 100, InnerRadius = 100, ResultVar = "Chance" } },
      { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "Chance", OutputAngleVar = "Roll" } },
      { Function = BBMath, Params = { Src1Var = "Roll", Src1Value = 0, Src2Value = 190, DestVar = "Pace", MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Pace", Src1Value = 0, Src2Value = 2.95, DestVar = "Pace", MathOp = MO_ADD } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Idle1", ScaleTime = 0, ScaleTimeVar = "Pace", TargetVar = "Owner",
          Loop = false, Blend = true, Lock = true } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Stage", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.51, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stage", DestVarTable = "InstanceVars", SrcValue = 2 } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_E_Mine_Ready_Green.troy", BindObjectVar = "Owner",
          EffectNameForOtherTeam = "Jinx_E_Mine_Ready_Red.troy", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ready",
          EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Stage", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Bit", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "Owner", Range = 110,
          Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1, BuffNameFilter = "JinxEMineMarker",
          InclusiveBuffFilter = false }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Bit", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Unit" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Bit", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Attacker", BuffName = "JinxEMineMarker",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBBreakSpellShields, Params = { TargetVar = "Prey" } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Attacker", BuffName = "JinxEMineSnare",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Snare, MaxStack = 1, NumberOfStacks = 1,
            Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
    } },
  } },
}
-- The trap goes in the same frame (Riot); the length of its Idle1 is drawn between 2 and 3.9 (Riot).
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Stage", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Ready", EffectIDVarTable = "InstanceVars" } },
  } },
  { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Idle1", Blend = true } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
  { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 250, PosVar = "Here", Duration = 2,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  { Function = BBIf, Params = { Src1Var = "Bit", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Attack1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = false } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_E_Mine_Trigger.troy", BindObjectVar = "Nothing", PosVar = "Here",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_E_Mine_Explosion.troy", BindObjectVar = "Nothing", PosVar = "Here",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_E_Mine_Trigger_Sound.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "Here", Range = 215,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "Level",
        SrcVarTable = "InstanceVars" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "JinxEFireBurn",
        BuffAddType = BUFF_STACKS_AND_OVERLAPS, StacksExclusive = false, BuffType = BUFF_Damage, MaxStack = 3, NumberOfStacks = 1,
        Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 1000000,
      DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBIf, Params = { Src1Var = "Bit", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Death1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false,
        Lock = false } },
  } },
}
