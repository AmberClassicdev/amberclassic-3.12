-- NOT RETAIL: written for Amberline (150/scripts/README.md). The shadow of Zed's emotes, in place until he moves or it is called again
-- (Riot, 9 of 9). It carries Zed_Clone_idle and ends as his other shadows do. It faces the way he faces for a taunt or a joke, the
-- other way for a dance (3.11 to 3.13 replays: 7 dances, 6 taunts and 2 jokes, every one). The clips are Riot's: Dance_Overwrite for both, Taunt_KG and
-- Taunt_SH, Joke_KG_win and Joke_SH_loss. The client also has Joke_KG_loss and Joke_SH_win, never seen in a replay (one joke seen): the
-- even chance given to the two is ours. Taunt gets its own clip back at the next update; Dance and Joke keep theirs.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "EmoteId", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Taunt", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
  { Function = BBSetVarInTable, Params = { DestVar = "From", DestVarTable = "InstanceVars", SrcVar = "Here" } },
  { Function = BBSpawnMinion, Params = { Name = "Shadow", Skin = "ZedShadow", AiScript = "idle.lua", PosVar = "Here", Team = TEAM_NEUTRAL,
      TeamVar = "TeamID", Stunned = false, Rooted = false, Silenced = false, Invulnerable = true, MagicImmune = true,
      IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Shadow", GoldRedirectTargetVar = "Owner" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Shadow", DestVarTable = "InstanceVars", SrcVar = "Shadow" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 300, OffsetAngle = 0, PositionVar = "Face" } },
  { Function = BBIf, Params = { Src1Var = "EmoteId", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 300, OffsetAngle = 180, PositionVar = "Face" } },
  } },
  { Function = BBFaceDirection, Params = { TargetVar = "Shadow", LocationVar = "Face" } },
  { Function = BBIf, Params = { Src1Var = "EmoteId", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Dance_Overwrite", ScaleTime = 0, TargetVar = "Shadow", Loop = false,
        Blend = false, Lock = true } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Dance", OverrideAnim = "Dance_Overwrite", OwnerVar = "Owner" } },
  } },
  { Function = BBIf, Params = { Src1Var = "EmoteId", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Taunt", DestVarTable = "InstanceVars", SrcValue = 1 } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Taunt_SH", ScaleTime = 0, TargetVar = "Shadow", Loop = false, Blend = false,
        Lock = true } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "Taunt_KG", OwnerVar = "Owner" } },
  } },
  { Function = BBIf, Params = { Src1Var = "EmoteId", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Wins", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Chance", SrcValue = 0.5 } },
    { Function = BBIf, Params = { Src1Var = "Chance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Wins", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Wins", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Joke_SH_loss", ScaleTime = 0, TargetVar = "Shadow", Loop = false,
          Blend = false, Lock = true } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "Joke_KG_win", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Joke_SH_win", ScaleTime = 0, TargetVar = "Shadow", Loop = false,
          Blend = false, Lock = true } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "Joke_KG_loss", OwnerVar = "Owner" } },
    } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Clone_idle.troy", BindObjectVar = "Shadow",
      BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Idle",
      EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Taunt", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Taunt", DestVarTable = "InstanceVars", SrcValue = 0 } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "Over", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Over", SrcValue = 1 } },
  } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "From", PointVarTable = "InstanceVars",
      DestVar = "Moved" } },
  { Function = BBIf, Params = { Src1Var = "Moved", Value2 = 1, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Over", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Over", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Shadow", SrcVar = "Shadow", SrcVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Idle", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Taunt", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
  } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Shadow", PositionVar = "ShadowPos" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneDeath.troy", BindObjectVar = "Nothing",
        PosVar = "ShadowPos", TargetObjectVar = "Shadow", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
        UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
        SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneDeath.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos",
        TargetObjectVar = "Shadow", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBSetStatus, Params = { TargetVar = "Shadow", SrcValue = true, Status = SetNoRender } },
  { Function = BBSetStatus, Params = { TargetVar = "Shadow", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Shadow", CallForHelpAttackerVar = "Shadow", TargetVar = "Shadow", Damage = 1000000,
      DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}
