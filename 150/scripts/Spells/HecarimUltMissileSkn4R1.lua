-- NOT RETAIL. Arcade Hecarim's rider: HecarimUltMissile under the name its own record draws (HecarimUlt.lua).
TargetExecuteBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Target", BuffName = "HecarimRampMarker", AttackerVar = "Owner" }, SubBlocks = {
    
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "HecarimRampMarker", BuffAddType = BUFF_RENEW_EXISTING, BuffType = BUFF_Internal, Duration = 2, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0, IsHiddenOnClient = true } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBApplyDamage, Params = { TargetVar = "Target", AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", Damage = 0, DamageVar = "RiderDamage", DamageVarTable = "CharVars", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "hecarim_r_tar.troy", BindObjectVar = "Target", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  } },
}
