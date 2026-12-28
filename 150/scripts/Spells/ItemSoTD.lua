-- NOT RETAIL. Sword of the Divine. Client text of 3.12: "[client text]" The effects are the ones the 3.12 client's own stub of the script names.
CastingBreaksStealth = false
DoesntBreakShields = false
DoesntTriggerSpellCasts = true
IsDamagingSpell = false
NotSingleTargetSpell = true
AutoBuffActivateEffect = "sword_of_the_divine_03.troy"
AutoBuffActivateEffect2 = "sword_of_the_divine_02.troy"
AutoBuffActivateAttachBoneName2 = "R_hand"
AutoBuffActivateEffect3 = "sword_of_the_divine_02.troy"
AutoBuffActivateAttachBoneName3 = "L_hand"
AutoBuffActivateEffect4 = "sword_of_the_divine_01.troy"
SelfExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemSoTD",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemSoTD", Src = 60 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Crits", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 1 } },
  { Function = BBIncStat, Params = { Stat = IncFlatCritChanceMod, TargetVar = "Owner", Delta = 1 } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Critical, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Crits", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Crits",
        DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBIf, Params = { Src1Var = "Crits", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
