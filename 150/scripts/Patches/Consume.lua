-- NOT RETAIL. Patch notes V3.7, tooltip: what Nunu eats gives a bonus for Effect3 seconds (NunuQBuffGolem, Lizard, Wolf, Wraith, preloaded by the 3.12 stub).
-- Vilemaw (Twisted Treeline) is left out: its name was not read.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Append = {
    -- V3.6 notes: Visionary is spent when Consume resolves (Visionary.lua), not if the target dies first.
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "Visionary", ResetDuration = 0 } },
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "EatenSkin312" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "AncientGolem", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "Golem", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "SmallGolem", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "Worm", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "Dragon", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "LizardElder", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "YoungLizard", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "GiantWolf", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 3 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "Wolf", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 3 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "wolf", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 3 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "Wraith", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 4 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "LesserWraith", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 4 } },
    } },
    { Function = BBIf, Params = { Src1Var = "EatenSkin312", Value2 = "GreatWraith", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Meal312", SrcValue = 4 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Meal312", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "MealLevel312", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "MealTime312", SpellName = "Consume", Effect = 3, LevelVar = "MealLevel312" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Meal312", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "NunuQBuffGolem", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "MealTime312" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Meal312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "NunuQBuffLizard", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "MealTime312" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Meal312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "NunuQBuffWolf", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "MealTime312" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Meal312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "NunuQBuffWraith", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "MealTime312" } },
    } },
  } },
}
