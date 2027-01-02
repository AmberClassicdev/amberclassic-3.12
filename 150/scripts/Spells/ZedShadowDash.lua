-- NOT RETAIL: written for Amberline (150/scripts/README.md). Living Shadow (W), 3.12.0.258. ZedShadowDashMissile flies to the point, at
-- most CastRange away (600: the replays reach it, not the 550 shown), and leaves the shadow there. The slot becomes ZedW2 for the 4.5 s of
-- ZedWHandler; the cooldown runs from this cast and is shown when the slot comes back (Riot: SetCooldown 0 with ZedW2, the rest with
-- ZedShadowDash).
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell2_cast", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false,
      Lock = false } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange1", SpellName = "ZedShadowDash" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Distance" } },
  { Function = BBIf, Params = { Src1Var = "Distance", Src2Var = "Reach", CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
        PositionVar = "TargetPos" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcVar = "Reach" } },
  } },
  -- Riot, 3.12 replays (numbers in WallLandings312Checks): a point nearer than about 375 sends the shadow 400 away. A blocked point gives the
  -- one 40 farther when that is free, else the first free one on the way back, every 10.
  { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 375, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcValue = 400 } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 400, OffsetAngle = 0, PositionVar = "TargetPos" } },
  } },
  { Function = BBIsPathable, Params = { DestPosVar = "TargetPos", ResultVar = "Open" } },
  { Function = BBIf, Params = { Src1Var = "Open", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Distance", Src1Value = 0, Src2Value = 40, DestVar = "Step", MathOp = MO_ADD } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Step", OffsetAngle = 0,
        PositionVar = "TargetPos" } },
    { Function = BBIsPathable, Params = { DestPosVar = "TargetPos", ResultVar = "Open" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcVar = "Distance" } },
    { Function = BBWhile, Params = { Src1Var = "Open", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Step", Src1Value = 0, Src2Value = -10, DestVar = "Step", MathOp = MO_ADD } },
      { Function = BBIf, Params = { Src1Var = "Step", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "TargetPos" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Open", SrcValue = true } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Step", OffsetAngle = 0,
            PositionVar = "TargetPos" } },
        { Function = BBIsPathable, Params = { DestPosVar = "TargetPos", ResultVar = "Open" } },
      } },
    } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Cool", DataField = "Cooldown", SpellName = "ZedShadowDash", DataFieldByLevel = true,
      LevelVar = "Level" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Cool", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Cool",
      MathOp = MO_MULTIPLY } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Cool", Src2Value = 0, DestVar = "ZedWReady",
      DestVarTable = "CharVars", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedWFlight", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedWSwap", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedEPending", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedWHandler",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 4.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ZedW2",
      TargetVar = "Owner" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 1, Src = 0, BroadcastEvent = false } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 4, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}
