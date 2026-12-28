-- NOT RETAIL. Randuin's Omen. Client text of 3.12: "[client text]" @f2@ and @f3@ are half a second for each 100 armor and each 100 magic resist. The radius,
-- 500, is the record's CastRadius.
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
PersistsThroughDeath = true
NonDispellable = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "RanduinsOmen", Src = 60 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "RanduinsOmen_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetArmor, Params = { DestVar = "Armor", TargetVar = "Owner" } },
  { Function = BBGetSpellBlock, Params = { DestVar = "Resist", TargetVar = "Owner" } },
  { Function = BBMath, Params = { Src1Var = "Armor", Src1Value = 0, Src2Var = "Resist", Src2Value = 0, DestVar = "Total", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Total", Src1Value = 0, Src2Value = 0.005, DestVar = "Time", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Value = 2, DestVar = "Time", MathOp = MO_ADD } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 500,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.35 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "Slow",
        BuffAddType = BUFF_STACKS_AND_OVERLAPS, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 100, NumberOfStacks = 1,
        Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true,
        IsHiddenOnClient = false } },
    { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Unit", SourceVar = "Attacker" } },
  } },
}
