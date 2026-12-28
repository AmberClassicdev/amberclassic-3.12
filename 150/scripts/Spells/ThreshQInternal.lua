-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Sentence's wind-up is over: the scythe leaves (Riot: 0.49 to 0.52 s
-- after the cast).
SelfExecuteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "ThreshQEnd", PosVarTable = "CharVars",
        EndPosVar = "ThreshQEnd", EndPosVarTable = "CharVars", OverrideCastPosition = false, SlotNumber = 0, SlotType = ExtraSlots,
        OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true,
        UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
}
