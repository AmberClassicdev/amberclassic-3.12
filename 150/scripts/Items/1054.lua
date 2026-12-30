-- NOT RETAIL. Doran's Shield (3.12). Client text of 3.12: "[client text]"
-- The 8 come off before armor (3.12 replays: 39.5 where a block after armor gives 37.5).
ItemOnPreMitigationDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_ATTACK }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {1054},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 8, DestVar = "DamageAmount",
            MathOp = MO_SUBTRACT } },
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0, DestVar = "DamageAmount", MathOp = MO_MAX } },
      } },
    } },
  } },
}
