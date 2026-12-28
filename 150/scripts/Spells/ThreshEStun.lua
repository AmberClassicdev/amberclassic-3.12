-- NOT RETAIL: written for Amberline (150/scripts/README.md). Pushed by Flay for 0.5 s, then slowed by Effect2 percent of ThreshE for the 1
-- s that is left of the tooltip's 1.5.
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "ThreshE", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = -0.01, DestVar = "MoveSpeedMod",
        DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
    { Function = BBSetVarInTable, Params = { DestVar = "AttackSpeedMod", DestVarTable = "NextBuffVars", SrcValue = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "Slow",
        BuffAddType = BUFF_STACKS_AND_OVERLAPS, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 100, NumberOfStacks = 1,
        Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  } },
}
