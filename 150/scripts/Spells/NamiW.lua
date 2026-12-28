-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ebb and Flow (W), 3.12.0.258: the stream goes to the target (NamiWAlly or
-- NamiWEnemy), then from ally to enemy and back (NamiWMissileEnemy, NamiWMissileAlly), three champions at most and each once. Allies are
-- healed for Effect3 (+ Coefficient2 x ability power), enemies take Effect1 (+ Coefficient). Each bounce is worth 15 percent less than the
-- one before (wiki; taken as 0.85 then 0.85 x 0.85). On herself it starts at once (Riot). A bounce reaches CastRadiusSecondary of the
-- record; the nearest champion is taken (choice not proven). The buff NamiW, internal, marks who has been reached.
TargetExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "NamiWShare", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBGetSpellEffect, Params = { DestVar = "NamiWLeft", DestVarTable = "CharVars", Effect = 2, SpellName = "NamiW",
      LevelVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Mine", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Target", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Mine", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Mine", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiW",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSetVarInTable, Params = { DestVar = "Share", SrcVar = "NamiWShare", SrcVarTable = "CharVars" } },
    { Function = BBMath, Params = { Src1Var = "NamiWShare", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0.85,
        DestVar = "NamiWShare", DestVarTable = "CharVars", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "NamiWLeft", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "NamiWLeft",
        DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Amount", Effect = 3, SpellName = "NamiW", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 2, SpellName = "NamiW" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Amount", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Amount",
        MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Amount", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "Amount",
        MathOp = MO_MULTIPLY } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_W_heal.troy", BindObjectVar = "Target", TargetObjectVar = "Target",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_W_tar_ally.troy", BindObjectVar = "Target", TargetObjectVar = "Target",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
    { Function = BBIncHealth, Params = { TargetVar = "Target", HealerVar = "Owner", Delta = 0, DeltaVar = "Amount" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiPassiveDebuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBIf, Params = { Src1Var = "NamiWLeft", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRadiusSecondary", SpellName = "NamiW" } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "FromPos" } },
      { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 0,
          RangeVar = "Reach", Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1,
          BuffNameFilter = "NamiW", InclusiveBuffFilter = false }, SubBlocks = {
        { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Unit", PosVar = "Unit", EndPosVar = "Unit",
            OverrideCastPosition = true, OverrideCastPosVar = "FromPos", SlotNumber = 3, SlotType = ExtraSlots, OverrideForceLevel = 0,
            OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
            ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
      } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", Src2Var = "Owner", CompareOp = CO_SAME_TEAM }, SubBlocks = {
        { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Target", PosVar = "Target", EndPosVar = "Target",
            OverrideCastPosition = false, SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
            OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
            UpdateAutoAttackTimer = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
        { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Target", PosVar = "Target", EndPosVar = "Target",
            OverrideCastPosition = false, SlotNumber = 6, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
            OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
            UpdateAutoAttackTimer = false } },
      } },
    } },
  } },
}
