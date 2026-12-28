-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Mark: after 3 s the target takes Zed's attack damage x Coefficient plus
-- Effect2 percent of the physical and magic damage he and his shadows dealt to it meanwhile, counted before resistances (wiki, quoting
-- Riot). Zed_Base_R_buf_tell is shown once the damage would kill (Riot; how the server decided it is not known: here the damage after no
-- resistance is compared with the target's health).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Rank", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Stored", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Told", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 100, TargetVar = "Owner", Duration = 3.5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Ult_DelayedDamage_tar.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
      FacesTarget = false } },
}
BuffOnPreMitigationDamageBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Attacker", BuffName = "ZedUltExecute" }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Stored", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "DamageAmount",
          Src2Value = 0, DestVar = "Stored", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Told", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Attacker", DestVar = "Pop" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1, SpellName = "ZedUlt" } },
    { Function = BBMath, Params = { Src1Var = "Pop", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, DestVar = "Pop",
        MathOp = MO_MULTIPLY } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "ZedUlt", LevelVar = "Rank",
        LevelVarTable = "InstanceVars" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Stored", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Percent", Src2Value = 0,
        DestVar = "Share", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Pop", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "Pop", MathOp = MO_ADD } },
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBIf, Params = { Src1Var = "Pop", Src2Var = "Health", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Told", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Base_R_buf_tell.troy", BindObjectVar = "Owner",
          BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Tell",
          EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Told", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Tell", EffectIDVarTable = "InstanceVars" } },
  } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Attacker", DestVar = "Pop" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1, SpellName = "ZedUlt" } },
    { Function = BBMath, Params = { Src1Var = "Pop", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, DestVar = "Pop",
        MathOp = MO_MULTIPLY } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "ZedUlt", LevelVar = "Rank",
        LevelVarTable = "InstanceVars" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Stored", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Percent", Src2Value = 0,
        DestVar = "Share", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Pop", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "Pop", MathOp = MO_ADD } },
    { Function = BBSetVarInTable, Params = { DestVar = "Marked", SrcVar = "Owner" } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Marked", Damage = 0,
        DamageVar = "Pop", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBIf, Params = { Src1Var = "Marked", CompareOp = CO_IS_DEAD }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Ult_pop_kill.troy", BindObjectVar = "Marked",
          BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "zed_ult_pop_kill_self_sound.troy", BindObjectVar = "Attacker",
          BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Ult_pop_nokill.troy", BindObjectVar = "Marked",
          BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
