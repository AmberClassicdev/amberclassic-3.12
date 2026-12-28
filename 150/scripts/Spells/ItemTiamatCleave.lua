-- NOT RETAIL. Tiamat and Ravenous Hydra. Client text of 3.12: "[client text]" The blow falls 0.25 seconds after the
-- use (OverrideCastTime of the record); the cooldown starts with the use. The radius, 400, is the wiki's (October 2013). Reconstruction:
-- 100% up to 185 from the holder, then an even fall to 60% at 400.
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemTiamatCleave", Src = 10 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Hydra", DestVarTable = "NextBuffVars", SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "ItemID", Value2 = 3074, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hydra", DestVarTable = "NextBuffVars", SrcValue = true } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemTiamatCleave",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBIf, Params = { Src1Var = "Hydra", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "TiamatMelee_itm_hydra_active.troy", BindObjectVar = "Nothing",
          PosVar = "Owner", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "TiamatMelee_itm_active.troy", BindObjectVar = "Nothing",
          PosVar = "Owner", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 400,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Unit", DestVar = "Gap" } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 185, DestVar = "Gap", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 0, DestVar = "Gap", MathOp = MO_MAX } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 215, DestVar = "Fall", MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Fall", Src1Value = 0, Src2Value = 1, DestVar = "Fall", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "Fall", Src1Value = 0, Src2Value = 0.4, DestVar = "Fall", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Fall", Src2Value = 0, DestVar = "Share", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "Damage",
          MathOp = MO_MULTIPLY } },
      { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
      { Function = BBGetPAROrHealth, Params = { DestVar = "Before", OwnerVar = "Unit", Function = GetHealth, PARType = PAR_MANA } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
          DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
          SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
      { Function = BBGetPAROrHealth, Params = { DestVar = "After", OwnerVar = "Unit", Function = GetHealth, PARType = PAR_MANA } },
      { Function = BBIf, Params = { Src1Var = "Hydra", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Before", Src1Value = 0, Src2Var = "After", Src2Value = 0, DestVar = "Taken",
            MathOp = MO_SUBTRACT } },
        { Function = BBMath, Params = { Src1Var = "Taken", Src1Value = 0, Src2Value = 0, DestVar = "Taken", MathOp = MO_MAX } },
        { Function = BBGetStat, Params = { Stat = GetPercentLifeStealMod, TargetVar = "Owner", DestVar = "LifeSteal" } },
        { Function = BBMath, Params = { Src1Var = "Taken", Src1Value = 0, Src2Var = "LifeSteal", Src2Value = 0, DestVar = "Back",
            MathOp = MO_MULTIPLY } },
        { Function = BBMath, Params = { Src1Var = "Back", Src1Value = 0, Src2Value = 0.5, DestVar = "Back", MathOp = MO_MULTIPLY } },
        { Function = BBIf, Params = { Src1Var = "Back", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Back" } },
        } },
      } },
    } },
  } },
}
