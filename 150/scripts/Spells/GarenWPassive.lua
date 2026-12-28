-- NOT RETAIL: written for Amberline (150/scripts/README.md). Courage's passive: 20 percent more armor and magic resist from items, runes
-- and masteries (tooltip; "bonus" since 3.03). Its own part is left out of the count.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Armor", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Resist", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBGetStat, Params = { Stat = GetFlatArmorMod, TargetVar = "Owner", DestVar = "Armor" } },
    { Function = BBMath, Params = { Src1Var = "Armor", Src1Value = 0, Src2Var = "Armor", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Armor", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Armor", Src1Value = 0, Src2Value = 0.2, DestVar = "Armor", DestVarTable = "InstanceVars",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Armor", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "Armor",
        DestVarTable = "InstanceVars", MathOp = MO_MAX } },
    { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Armor",
        DeltaVarTable = "InstanceVars" } },
    { Function = BBGetStat, Params = { Stat = GetFlatSpellBlockMod, TargetVar = "Owner", DestVar = "Resist" } },
    { Function = BBMath, Params = { Src1Var = "Resist", Src1Value = 0, Src2Var = "Resist", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Resist", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Resist", Src1Value = 0, Src2Value = 0.2, DestVar = "Resist", DestVarTable = "InstanceVars",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Resist", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "Resist",
        DestVarTable = "InstanceVars", MathOp = MO_MAX } },
    { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Resist",
        DeltaVarTable = "InstanceVars" } },
  } },
}
