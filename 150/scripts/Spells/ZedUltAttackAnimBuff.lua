-- NOT RETAIL: written for Amberline (150/scripts/README.md). One of the two shadows that strike with Zed: it fades with Zed_Ult_DashEnd
-- (Riot).
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "ShadowPos" } },
  { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Spell4_strike", Blend = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_Ult_DashEnd.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 1000000,
      DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}
