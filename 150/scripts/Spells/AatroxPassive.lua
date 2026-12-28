-- NOT RETAIL: written for Amberline (150/scripts/README.md). Blood Well: what his spells cost him goes into it (its size is his resource,
-- 30 + 45 per level in his record). 1 percent of attack speed per 2 percent of blood (tooltip); after 5 s without damage dealt or taken it
-- loses 2 percent of its size per second (wiki; tooltip: "2% a second while out of combat"). Damage that would kill him while
-- AatroxPassiveReady stands is stopped and AatroxPassiveDeath begins. Riot tells the client the colour of the bar four times a second: 0
-- ready, 1 spent.
PersistsThroughDeath = true
OnPreDamagePriority = 4
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Blood", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_OTHER } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Size", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_OTHER } },
  { Function = BBIf, Params = { Src1Var = "Size", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Blood", Src1Value = 0, Src2Var = "Size", Src2Value = 0, DestVar = "Haste",
        MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Value = 0.5, DestVar = "Haste", MathOp = MO_MULTIPLY } },
    { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste" } },
  } },
}
BuffOnTakeDamageBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "AatroxFight", SecondsVarTable = "CharVars" } },
}
BuffOnDealDamageBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "AatroxFight", SecondsVarTable = "CharVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "AatroxBorn", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "AatroxBorn", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBGetPAROrHealth, Params = { DestVar = "Blood", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_OTHER } },
    { Function = BBMath, Params = { Src1Var = "Blood", Src1Value = 0, Src2Value = -1, DestVar = "Blood", MathOp = MO_MULTIPLY } },
    { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_OTHER, DeltaVar = "Blood" } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.26, TrackTimeVar = "Beat", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveReady" }, SubBlocks = {
      { Function = BBSetResourceState312, Params = { TargetVar = "Owner", State = 0 } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveDeath" }, SubBlocks = {
        { Function = BBSetResourceState312, Params = { TargetVar = "Owner", State = 0 } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSetResourceState312, Params = { TargetVar = "Owner", State = 1 } },
      } },
    } },
  } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "AatroxFight", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Calm", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Calm", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "AatroxDrain", Src2VarTable = "CharVars", Src2Value = 0,
        DestVar = "Wait", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "Wait", Value2 = 0.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "AatroxDrain", DestVarTable = "CharVars", SrcVar = "Now" } },
      { Function = BBGetPAROrHealth, Params = { DestVar = "Size", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_OTHER } },
      { Function = BBMath, Params = { Src1Var = "Size", Src1Value = 0, Src2Value = -0.01, DestVar = "Drip", MathOp = MO_MULTIPLY } },
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_OTHER, DeltaVar = "Drip" } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 5, TrackTimeVar = "Tips", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.1, DestVar = "QCost", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.05, DestVar = "ECost", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "QCost", Index = 3, SlotNumber = 0, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ECost", Index = 3, SlotNumber = 2, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "WLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Hurt", Effect = 2, SpellName = "AatroxW", LevelVar = "WLevel" } },
      { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Hurt", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Value = 0.25, DestVar = "Hurt", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Hurt", Index = 4, SlotNumber = 1, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "More", Effect = 3, SpellName = "AatroxW", LevelVar = "WLevel" } },
      { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Value = 0.25, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "More", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "More", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "More", Src1Value = 0, Src2Value = 2, DestVar = "More", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "More", Index = 5, SlotNumber = 1, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveDeath" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveReady" }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Src2Var = "Health", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 1, DestVar = "DamageAmount", MathOp = MO_SUBTRACT } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxQ", ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxQDescent",
          ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveReady",
          ResetDuration = 0 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveDeath",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 3.25, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
