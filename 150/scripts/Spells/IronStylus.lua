-- NOT RETAIL. Locket of the Iron Solari. Client text of 3.12: "[client text]" @f1@ is 10 for each level. The radius, 700, is the record's CastRadius. A champion who had
-- one in the last 8 seconds gets half (buff IronStylusCheck, Riot's 3.12 replays: type 3, 8 seconds).
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
PersistsThroughDeath = true
NonDispellable = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "IronStylus", Src = 60 } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 10, DestVar = "Full", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Full", Src1Value = 0, Src2Value = 50, DestVar = "Full", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Full", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "ironstylus_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
      Flags = "AffectFriends AffectHeroes AlwaysSelf ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Shield", DestVarTable = "NextBuffVars", SrcVar = "Full" } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", BuffName = "IronStylusCheck" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Shield", DestVarTable = "NextBuffVars", SrcVar = "Half" } },
    } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "IronStylusBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = false, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Unit", BuffName = "IronStylusCheck",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = false, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
