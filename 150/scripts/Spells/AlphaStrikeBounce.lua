-- NOT RETAIL: written for Amberline (150/scripts/README.md). Alpha Strike goes on from the unit it struck to this one.
TargetExecuteBuildingBlocks = {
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
