-- Spirit Guard Udyr (skin 3), Turtle Stance at rank 5: his attack takes this name in the same slot, 18 attacks in a replay of 3.11 (37f85301).
-- NOT RETAIL: the 3.12 client ships this script empty. Same hit as the plain attack of the stance (its patched 1.0.0.132 script).
TargetExecuteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
          OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBSetVarInTable, Params = { DestVar = "DrainPercent", DestVarTable = "NextBuffVars", SrcValueByLevel = { 0.1, 0.12, 0.14, 0.16, 0.18 } } },
      { Function = BBMath, Params = { Src2Var = "DrainPercent", Src2VarTable = "NextBuffVars", Src1Value = 0, Src2Value = 0,
          DestVar = "ManaDrainPercent", DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "GlobalDrainMana", BuffAddType = BUFF_REPLACE_EXISTING,
          StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 0.01, BuffVarsTable = "NextBuffVars", TickRate = 0,
          CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseDamage" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "BaseDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}
