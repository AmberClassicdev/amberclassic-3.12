-- NOT RETAIL. What Mikael's Crucible does on arrival (Spells/ItemMorellosBane.lua).
CastingBreaksStealth = true
DoesntBreakShields = false
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Stun } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Snare } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Taunt } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Fear } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Silence } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Target", Type = BUFF_Slow } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.1, DestVar = "Healing", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Healing", Src1Value = 0, Src2Value = 150, DestVar = "Healing", MathOp = MO_ADD } },
  { Function = BBIncHealth, Params = { TargetVar = "Target", HealerVar = "Owner", Delta = 0, DeltaVar = "Healing" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Summoner_Boost.troy", BindObjectVar = "Target", TargetObjectVar = "Target",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
