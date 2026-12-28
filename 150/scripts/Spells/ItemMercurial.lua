-- NOT RETAIL. Mercurial Scimitar. Client text of 3.12: "[client text]" The effects are the ones the 3.12 client's own stub of the script
-- names. The replays (3 uses) give the melee buff the type of a combat enhancer, and show Summoner_Boost on the holder when the use removes a
-- debuff (2 uses of 2) and not when there is none.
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
  { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = false } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_CombatDehancer }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Stun }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Silence }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Taunt }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Polymorph }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Slow }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Snare }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Damage }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Fear }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Charm }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Poison }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Suppression }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Blind }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Sleep }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Shred }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Held", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Held", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Summoner_Boost.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  } },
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
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 1,
        BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemMercurial", Src = 90 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0.5 } },
}
