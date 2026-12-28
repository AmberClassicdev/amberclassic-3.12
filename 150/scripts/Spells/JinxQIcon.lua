-- NOT RETAIL: written for Amberline (150/scripts/README.md). Pow-Pow, the minigun: each attack adds a stack of JinxQRamp when it leaves
-- (Riot: 0.16 to 0.29 s after the attack starts), and each stack is a third of Effect1 of JinxQ in attack speed. The flash of the muzzle
-- depends on the distance of the target; the bounds are read from 46 attacks on units that stood still (short 342 to 359, medium 399 to
-- 579, long 553 to 698, long2 614 to 652) and are approximate.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Firing", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Haste", Effect = 1, SpellName = "JinxQ", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Var = "JinxRamp", Src2VarTable = "CharVars", Src2Value = 0,
        DestVar = "Haste", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Value = 300, DestVar = "Haste", MathOp = MO_DIVIDE } },
    { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste" } },
  } },
}
-- The flash of the last shot goes out when she walks off (Riot: half of the flashes, 0.1 to 0.6 s after the shot, as she leaves her
-- attack).
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "JinxDrop", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "JinxDrop", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBMath, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "JinxRamp",
        DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQRamp",
          BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 3, NumberOfStacks = 0,
          NumberOfStacksVar = "JinxRamp", NumberOfStacksVarTable = "CharVars", Duration = 2.5, BuffVarsTable = "NextBuffVars",
          TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Firing", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "FiredAt", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Age", MathOp = MO_SUBTRACT } },
    { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "Moving", Status = IsMoving } },
    { Function = BBIf, Params = { Src1Var = "Moving", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Firing", DestVarTable = "InstanceVars", SrcValue = 0 } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Flash", EffectIDVarTable = "InstanceVars" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.7, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Firing", DestVarTable = "InstanceVars", SrcValue = 0 } },
      } },
    } },
  } },
}
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "FromHere", DestVar = "Gap" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Crit", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Critical, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Crit", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Crit", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 200, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Crit_Cas_PointBlank.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 375, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Crit_Cas_Short.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 566, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Crit_Cas_Medium.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 633, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Crit_Long.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 99999, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Crit_Long2.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 200, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_PointBlank.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 375, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Short.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 566, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Medium.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 633, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Long.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Drawn", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 99999, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Drawn", SrcValue = 1 } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Minigun_Cas_Long2.troy", BindObjectVar = "Owner",
            BoneName = "Cstm_Buffbone_Minigun", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Flash",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "Firing", DestVarTable = "InstanceVars", SrcValue = 1 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "FiredAt", SecondsVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "JinxRamp",
      DestVarTable = "CharVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 3, DestVar = "JinxRamp",
      DestVarTable = "CharVars", MathOp = MO_MIN } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQRamp",
      BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 3, NumberOfStacks = 1,
      Duration = 2.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
