-- NOT RETAIL. Client text of 3.12: "[client text]" Riot's 3.12 replays: the buff ItemMiniRegenPotion,
-- type 13, 10 seconds. A second dose waits for the end of the first, as the 1.0.0.132 potions do.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "Regenerationpotion_itm.troy"
AutoBuffActivateEffect2 = "ManaPotion_itm.troy"
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Target", BuffName = "ItemMiniRegenPotion",
      BuffAddType = BUFF_STACKS_AND_CONTINUE, StacksExclusive = true, BuffType = BUFF_Heal, MaxStack = 5, NumberOfStacks = 1,
      Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBGetBuffCountFromAll, Params = { DestVar = "BiscuitDoses", DestVarTable = "CharVars", TargetVar = "Owner",
      BuffName = "ItemMiniRegenPotion" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 8 } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 5 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "BiscuitDoses", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "BiscuitDoses", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "Left",
        MathOp = MO_SUBTRACT } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemMiniRegenPotion",
        BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Heal, MaxStack = 5, NumberOfStacks = 0,
        NumberOfStacksVar = "Left", Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
        IsHiddenOnClient = false } },
    { Function = BBSetVarInTable, Params = { DestVar = "BiscuitDoses", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
}
