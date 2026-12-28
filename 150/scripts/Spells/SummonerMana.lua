-- NOT RETAIL. SummonerMana (Clarity) at its 3.12 rules; the 3.12 release ships no code. Patch notes V1.0.0.152, Summoner Spells: "Now
--   restores 40% maximum mana to you and nearby allies", "Summoner's Insight now increases the mana restoration by 25%, up from 20% (total
--   50% max mana to you and allies)". Client text: "[client text]".
-- The numbers of the tooltip and the cooldowns are those of the 3.12 replays (summoner slots, all masteries). The scan (friendly champions
--   within 600) and the effects are those of the 1.0.0.132 script. The caster is served first, apart from the scan, because a scan does not
--   pick an untargetable unit (patch notes V1.0.0.134: "Heal and Clarity summoner spells will now restore health/mana to the caster even if
--   they are untargetable").
CastingBreaksStealth = true
NotSingleTargetSpell = true
DoesntTriggerSpellCasts = true
SpellUpdateTooltipBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "ManaShare", SrcValue = 40 } },
  { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ManaShare", SrcValue = 50 } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ManaShare", Index = 1, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ManaShare", Index = 2, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  { Function = BBSetVarInTable, Params = { DestVar = "BaseCooldown", SrcValue = 180 } },
  { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src2Value = 0 } },
    { Function = BBMath, Params = { DestVar = "BaseCooldown", MathOp = MO_MULTIPLY, Src1Var = "BaseCooldown", Src1Value = 0, Src2Var = "CooldownMultiplier", Src2Value = 0 } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "BaseCooldown", Index = 3, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
}
AdjustCooldownBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "BaseCooldown", SrcValue = 180 } },
  { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src2Value = 0 } },
    { Function = BBMath, Params = { DestVar = "BaseCooldown", MathOp = MO_MULTIPLY, Src1Var = "BaseCooldown", Src1Value = 0, Src2Var = "CooldownMultiplier", Src2Value = 0 } },
  } },
  { Function = BBSetReturnValue, Params = { SrcVar = "BaseCooldown" } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Summoner_Cast.troy", Flags = 0, EffectIDVar = "CastParticle", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "ManaShare", SrcValue = 40 } },
  { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ManaShare", SrcValue = 50 } },
  } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Summoner_Mana.troy", Flags = 0, EffectIDVar = "ManaParticle", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetPAROrHealth, Params = { Function = GetMaxPAR, OwnerVar = "Owner", DestVar = "MaxMana", PARType = PAR_MANA } },
  { Function = BBMath, Params = { DestVar = "ManaGiven", MathOp = MO_MULTIPLY, Src1Var = "MaxMana", Src1Value = 0, Src2Var = "ManaShare", Src2Value = 0 } },
  { Function = BBMath, Params = { DestVar = "ManaGiven", MathOp = MO_DIVIDE, Src1Var = "ManaGiven", Src1Value = 0, Src2Value = 100 } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "ManaGiven", PARType = PAR_MANA } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 600, Flags = "AffectFriends AffectHeroes NotAffectSelf ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Unit", EffectName = "Summoner_Mana.troy", Flags = 0, EffectIDVar = "ManaParticle", TargetObjectVar = "Unit", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBGetPAROrHealth, Params = { Function = GetMaxPAR, OwnerVar = "Unit", DestVar = "MaxMana", PARType = PAR_MANA } },
    { Function = BBMath, Params = { DestVar = "ManaGiven", MathOp = MO_MULTIPLY, Src1Var = "MaxMana", Src1Value = 0, Src2Var = "ManaShare", Src2Value = 0 } },
    { Function = BBMath, Params = { DestVar = "ManaGiven", MathOp = MO_DIVIDE, Src1Var = "ManaGiven", Src1Value = 0, Src2Value = 100 } },
    { Function = BBIncPAR, Params = { TargetVar = "Unit", Delta = 0, DeltaVar = "ManaGiven", PARType = PAR_MANA } },
  } },
}
