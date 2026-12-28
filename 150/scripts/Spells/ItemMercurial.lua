-- NOT RETAIL. Mercurial Scimitar. Client text of 3.12: "[client text]" The effects are the ones the 3.12 client's own stub of the script
-- names.
CastingBreaksStealth = false
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = false
NotSingleTargetSpell = true
AutoBuffActivateEffect = "Item_Mercurial.troy"
SelfExecuteBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "Summoner_Cast.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBDispellNegativeBuffs, Params = { AttackerVar = "Owner" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemMercurial",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 1,
        BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemMercurial", Src = 90 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0.5 } },
}
