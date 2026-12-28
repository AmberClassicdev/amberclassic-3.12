-- NOT RETAIL. Ninja Tabi - Alacrity (3.12). "[client text]" Alacrity: +15 movement speed,
-- which the record holds.
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_ATTACK }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
          ItemIDs = {3047, 3260, 3261, 3262, 3263, 3264}, DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.9, DestVar = "DamageAmount",
            MathOp = MO_MULTIPLY } },
      } },
    } },
  } },
}
