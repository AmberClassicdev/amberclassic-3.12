-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Mark's shadow on its way behind the target: about 0.35 s after Zed lands
-- it stands and becomes a shadow he can use and trade places with (Riot).
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "ZedRShadowBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 4.5, BuffVarsTable = "NextBuffVars", TickRate = 0.05, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormNinja_W_tar.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_W_tar.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing",
          Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
          FacesTarget = false } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellOffsetUnit312, Params = { OwnerVar = "Attacker", SlotNumber = 0, UnitVar = "Owner", State = false } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 1000000,
        DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}
