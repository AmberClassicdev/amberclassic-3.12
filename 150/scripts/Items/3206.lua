-- NOT RETAIL. Spirit of the Spectral Wraith (3.12). Client text of 3.12: "+10% Cooldown Reduction", "UNIQUE Passive: +20% Spell Vamp",
-- "[client text]" Smite's cooldown, 20% shorter: ItemSummonerCooldown.cs. Butcher:
-- true damage is not raised (wiki, 2013). Only the strongest item of each named passive counts.
ItemOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "UnitTeam" } },
    { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
          ItemIDs = {3206, 3207, 3209, 1080, 1039}, DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.3, DestVar = "DamageAmount",
            MathOp = MO_MULTIPLY } },
      } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3206},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", Delta = 0.2 } },
  } },
}
