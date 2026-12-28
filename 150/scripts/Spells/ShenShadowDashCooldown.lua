-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this buff with no code; the 1.0.0.132 file is empty too). Shadow Dash puts it
-- on each unit it taunts, with Shen as caster, for the taunt's duration (and the dash does not taunt a unit that holds it). It also carries the
-- damage reduction (1.0.0.134 notes: physical damage from taunted targets; V3.12: only their basic attacks, as the 3.12 tooltip says): the holder's
-- basic attacks on Shen are reduced by ShenShadowDash Effect3 percent (50, "@Effect3Amount@% reduced damage").
-- Choice: the 150 dash also preloads ShenShadowDashPassive (a buff with the Shadow Dash icon); how it was used is not known, so the reduction
-- is kept here, on the taunted unit.
BuffOnPreDealDamageBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Shen" } },
  { Function = BBIf, Params = { Src1Var = "Target", Src2Var = "Shen", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Value1 = DAMAGESOURCE_ATTACK, CompareOp = CO_DAMAGE_SOURCETYPE_IS }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "DashLevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Shen", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Reduction", Effect = 3, SpellName = "ShenShadowDash", LevelVar = "DashLevel" } },
      { Function = BBMath, Params = { Src1Value = 100, Src2Var = "Reduction", Src2Value = 0, DestVar = "Kept", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Kept", Src1Value = 0, Src2Value = 0.01, DestVar = "Kept", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "DamageAmount", Src2Var = "Kept", Src1Value = 0, Src2Value = 0, DestVar = "DamageAmount", MathOp = MO_MULTIPLY } },
    } },
  } },
}
