-- NOT RETAIL: written by hand (the client ships this script without code). Howling Gale's whirlwind in 3.12.
-- One spell for every charge: HowlingGaleSpell1 to 3 have no data in 3.12. CharVars.GaleCharge is the charge in seconds (0 to 3, HowlingGale).
-- Damage: Effect1 + Effect2 per second of HowlingGale, 75% of the ability power (tooltip and spell data).
-- Knock up (replays, 241 adds, 78 dashes): 0.5 + 0.17 seconds per second of charge, 50 units, gravity 54 less 11.56 per second of charge.
LineMissileEndsAtCastPosition312 = 1
TargetExecuteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Target", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hit", SrcValue = true } },
    { Function = BBGetStatus, Params = { TargetVar = "Target", DestVar = "IsStealthed", Status = GetStealthed } },
    { Function = BBIf, Params = { Src1Var = "IsStealthed", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
        { Function = BBCanSeeTarget, Params = { ViewerVar = "Owner", TargetVar = "Target", ResultVar = "Hit" } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Hit", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Base", SpellName = "HowlingGale", Effect = 1, LevelVar = "Level" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "PerSecond", SpellName = "HowlingGale", Effect = 2, LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "PerSecond", Src1Value = 0, Src2Var = "GaleCharge", Src2Value = 0, Src2VarTable = "CharVars", DestVar = "Bonus", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Base", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Damage", MathOp = MO_ADD } },
      { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0, DamageVar = "Damage", DamageType = MAGIC_DAMAGE,
          SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0.75, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      { Function = BBMath, Params = { Src1Var = "GaleCharge", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 0.17, DestVar = "Air", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Air", Src1Value = 0, Src2Value = 0.5, DestVar = "Air", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Value = 50, Src2Var = "Air", Src2Value = 0, MathOp = MO_DIVIDE, DestVar = "Speed", DestVarTable = "NextBuffVars" } },
      { Function = BBMath, Params = { Src1Var = "GaleCharge", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 11.56, DestVar = "Drop", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Value = 54, Src2Var = "Drop", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "Gravity", DestVarTable = "NextBuffVars" } },
      { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Target", Radius = 50, InnerRadius = 50, ResultVar = "BouncePos" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Position", DestVarTable = "NextBuffVars", SrcVar = "BouncePos" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "HowlingGaleSpell", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true, DurationVar = "Air" } },
    } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Position", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Gravity", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Position", SrcVar = "Position", SrcVarTable = "InstanceVars" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Position", Speed = 0, SpeedVar = "Speed", SpeedVarTable = "InstanceVars", Gravity = 0, GravityVar = "Gravity", GravityVarTable = "InstanceVars",
      MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING, IdealDistance = 50 } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
}
