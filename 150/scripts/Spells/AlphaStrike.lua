-- NOT RETAIL: written for Amberline (150/scripts/README.md). Alpha Strike (Q), 3.12.0.258. The strike goes to the target, then
-- AlphaStrikeBounce to the nearest enemy within BounceRadius not struck yet, four units at most (Riot = the 3.12 replays (two games with
-- Master Yi). a hop each 0.16 s). While it is out Master Yi cannot be seen, targeted, moved or ordered to attack, and his four abilities
-- are closed; summoner spells are not (wiki, October 2013). It ends beside the first unit struck. The damage comes with the end, from
-- AlphaStrikeTarget. If a strike is lost on the way he comes back half a second later.
CanCastBuildingBlocks = {
  { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "CanMove", Status = GetCanMove } },
  { Function = BBIf, Params = { Src1Var = "CanMove", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = true } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "AlphaOut", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AlphaHits", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AlphaFirst", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Last", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnLaunchMissileBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "AlphaOut", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "AlphaOut", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBGetGameTime, Params = { SecondsVar = "AlphaTime", SecondsVarTable = "CharVars" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_Q_Cas.troy", BindObjectVar = "Nothing", PosVar = "Here",
        BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 256, SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 0, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 2, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 3, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "AlphaOut", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "AlphaOut", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Time" } },
    { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Var = "AlphaTime", Src2VarTable = "CharVars", Src2Value = 0,
        DestVar = "Since", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "Since", Value2 = 0.5, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "AlphaOut", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "AlphaOut", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetNoRender } },
    { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetTargetable } },
    { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 0, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 2, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 3, TargetVar = "Owner",
        SpellbookType = SPELLBOOK_CHAMPION } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
          OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
          FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
    } },
  } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "AlphaStrikeMarker",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBMath, Params = { Src1Var = "AlphaHits", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "AlphaHits",
      DestVarTable = "CharVars", MathOp = MO_ADD } },
  { Function = BBGetGameTime, Params = { SecondsVar = "AlphaTime", SecondsVarTable = "CharVars" } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "AlphaStrikeTarget",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Fired", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "AlphaHits", Src1VarTable = "CharVars", Value2 = 4, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "From" } },
    -- Riot: each leap leaves 100 above the unit it starts from (306 of 306 in the 3.11 and 3.12 replays).
    { Function = BBOffsetPosition312, Params = { PosVar = "From", FromVar = "From", ToVar = "From", Along = 0, Side = 0, Raise = 100, ResultVar = "From" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "BounceRadius", SpellName = "AlphaStrikeBounce" } },
    { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 0,
        RangeVar = "Reach", Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit",
        MaximumUnitsToPick = 1, BuffNameFilter = "AlphaStrikeTarget", InclusiveBuffFilter = false }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Fired", SrcValue = 1 } },
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Unit", PosVar = "Unit", EndPosVar = "Unit",
          OverrideCastPosition = true, OverrideCastPosVar = "From", SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 0,
          OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
          ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Fired", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrike", ResetDuration = 0 } },
  } },
}
