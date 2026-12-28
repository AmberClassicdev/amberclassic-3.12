-- NOT RETAIL. The Black Cleaver (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique), "UNIQUE Passive: +10 Armor
-- Penetration", "[client text]" The hit that adds a stack does not profit from it (wiki, 2013).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3071},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorPenetrationMod, TargetVar = "Owner", Delta = 10 } },
  } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = PHYSICAL_DAMAGE, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Target", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "BlackCleaver",
              BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = false, BuffType = BUFF_Shred, MaxStack = 5, NumberOfStacks = 1,
              Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
