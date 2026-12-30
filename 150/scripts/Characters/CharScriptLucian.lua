-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lucian, the Purifier, 3.12.0.258: the buffs he always carries and what Riot
-- sends in the frame of a cast (two games of 3.12, one of 3.11).
CharOnActivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Cycle = 2, CritCycle = 2 } },
  { Function = BBSetVarInTable, Params = { DestVar = "LucianShotAt", DestVarTable = "CharVars", SrcValue = -1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "LucianSoundAt", DestVarTable = "CharVars", SrcValue = -1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "LucianHalf", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianTauntThresh",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
-- Riot: Lightslinger is armed in the frame Ardent Blaze and Relentless Pursuit are cast in, and by Piercing Light when it strikes
-- (LucianQ). Relentless Pursuit takes him to the point or 425 units towards it at 1350, one frame after the cast (85 casts: 410 to 440 for
-- far points, the point itself for near ones) and drops every slow. The Culling stops when LucianRDisable is cast.
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LucianQ", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBGetStatus, Params = { TargetVar = "Target", DestVar = "Moving", Status = IsMoving } },
      { Function = BBIf, Params = { Src1Var = "Moving", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Target", Distance = 80, OffsetAngle = 0,
            PositionVar = "TargetPos" } },
      } },
    } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LucianFrom", PositionVarTable = "CharVars" } },
    { Function = BBOffsetPosition312, Params = { PosVar = "LucianFrom", PosVarTable = "CharVars", FromVar = "LucianFrom",
        FromVarTable = "CharVars", ToVar = "TargetPos", Along = 1140, Side = 0, ResultVar = "LucianTo", ResultVarTable = "CharVars" } },
    { Function = BBOffsetPosition312, Params = { PosVar = "LucianFrom", PosVarTable = "CharVars", FromVar = "LucianFrom",
        FromVarTable = "CharVars", ToVar = "LucianTo", ToVarTable = "CharVars", Along = 100, Side = 0, ResultVar = "Front" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "lucian_q_laser_red.troy", BindObjectVar = "Nothing", PosHeight312 = 150, PosVar = "Front",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false, TargetPosVar = "LucianTo", TargetPosVarTable = "CharVars" } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LucianW", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Armed" } },
    { Function = BBMath, Params = { Src1Var = "Armed", Src1Value = 0, Src2Value = 4.5, DestVar = "LucianSoundAt",
        DestVarTable = "CharVars", MathOp = MO_ADD } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassiveBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LucianE", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
    { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Distance" } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 425, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 425, OffsetAngle = 0, PositionVar = "TargetPos" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcValue = 425 } },
    } },
    { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Slow } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Armed" } },
    { Function = BBMath, Params = { Src1Var = "Armed", Src1Value = 0, Src2Value = 4.5, DestVar = "LucianSoundAt",
        DestVarTable = "CharVars", MathOp = MO_ADD } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassiveBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_E_cas_trail.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Nothing", OrientTowardsVar = "TargetPos", Flags = 0, SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianE",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "TargetPos", Speed = 1350, Gravity = 0, MoveBackBy = 0,
        MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
        IdealDistance = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LucianRDisable", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR", ResetDuration = 0 } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
