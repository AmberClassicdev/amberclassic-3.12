-- NOT RETAIL: the 1.0.0.132 script with its amplification in BuffOnPreDamage. The shipped hook (BuffOnTakeDamage) runs once the health is taken here,
-- so the damage never grew. Replays: Talon's bleed ticks fall by 1.03 (rank one) when the mark ends (6.40 to 6.21, 8.38 to 8.13).
BuffTextureName = "TalonCutthroat.dds"
BuffName = "TalonDamageAmp"
AutoBuffActivateEffect = "talon_E_tar_dmg.troy"
AutoBuffActivateAttachBoneName = ""
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "AmpValue", RequiredVarTable = "InstanceVars" } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Caster" } },
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Caster", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "AmpValue", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "DamageAmount", MathOp = MO_MULTIPLY } },
  } },
}
