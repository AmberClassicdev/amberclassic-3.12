-- NOT RETAIL. Hunter's Machete (3.12). Client text of 3.12: "[client text]", "[client text]" Butcher: true damage is not raised (wiki, 2013). Only the
-- strongest item of each named passive counts.
ItemOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "UnitTeam" } },
    { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
          ItemIDs = {3206, 3207, 3209, 1080, 1039}, DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.1, DestVar = "DamageAmount",
            MathOp = MO_MULTIPLY } },
      } },
    } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "UnitTeam" } },
      { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
            ItemIDs = {3154, 3106, 1080, 1039}, DestVar = "Counted" } },
        { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
              Damage = 10, DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0,
              PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        } },
      } },
    } },
  } },
}
