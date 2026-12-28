-- NOT RETAIL. Client text of 3.12: "[client text]" Riot's 3.12 replays: the use
-- sends the new number of charges and the buff ItemCrystalFlask, type 13, for 11.75 seconds: 10 health and 5 mana a second. Items/2041.lua
-- refills it at the shop. A second charge waits for the end of the first, as the potions do.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "potion_manaheal.troy"
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Target", BuffName = "ItemCrystalFlask",
      BuffAddType = BUFF_STACKS_AND_CONTINUE, StacksExclusive = true, BuffType = BUFF_Heal, MaxStack = 5, NumberOfStacks = 1,
      Duration = 11.75, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBGetBuffCountFromAll, Params = { DestVar = "FlaskDoses", DestVarTable = "CharVars", TargetVar = "Owner",
      BuffName = "ItemCrystalFlask" } },
  { Function = BBGetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Charges" } },
  { Function = BBMath, Params = { Src1Var = "Charges", Src1Value = 0, Src2Value = 1, DestVar = "Charges", MathOp = MO_SUBTRACT } },
  { Function = BBSetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Charges = 0,
      ChargesVar = "Charges" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 10 } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 5 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "FlaskDoses", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "FlaskDoses", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "Left",
        MathOp = MO_SUBTRACT } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemCrystalFlask",
        BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Heal, MaxStack = 5, NumberOfStacks = 0,
        NumberOfStacksVar = "Left", Duration = 11.75, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
        IsHiddenOnClient = false } },
    { Function = BBSetVarInTable, Params = { DestVar = "FlaskDoses", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
}
