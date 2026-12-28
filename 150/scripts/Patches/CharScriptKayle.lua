-- NOT RETAIL. CharScriptKayle (1.0.0.132 script) with the V3.03 change to Reckoning: "No longer amplifies damage while the target is slowed".
-- Righteous Fury's tooltip (3.12): @f2@ is the attack damage part of the splash, 20 to 40% of the attack damage (3.12 replays: 831 sends).
Patches = {
  { Global = "CharOnPreDealDamageBuildingBlocks", Function = "BBMath", Where = { DestVar = "DamageAmount" }, Count = 1,
    Blocks = {} },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellLevel, OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SpellSlotValue = 2, DestVar = "Level" } },
    { Function = BBIf, Params = { Src1Var = "Level", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Splash", SrcValueByLevel = { 0.2, 0.25, 0.3, 0.35, 0.4 } } },
      { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "SplashAD" } },
      { Function = BBMath, Params = { Src1Var = "SplashAD", Src1Value = 0, Src2Var = "Splash", Src2Value = 0, DestVar = "SplashAD", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "SplashAD", Index = 2, SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}
