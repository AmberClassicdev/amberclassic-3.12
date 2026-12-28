-- NOT RETAIL. Youmuu's Ghostblade. Client text of 3.12: "[client text]" The buff is Spells/SpectralFury.lua.
DoesntTriggerSpellCasts = true
PersistsThroughDeath = true
SelfExecuteBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "spectral_fury_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SpectralFury",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
        Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SpectralFury",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "YoumusBlade", Src = 45 } },
}
