-- NOT RETAIL. Liandry's Torment (3.12). Client text of 3.12: "[client text]", "[client text]" Riot's
-- 3.12 replays: ZephyrsLamentBurn, 2.9 seconds.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3151, 3136},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMagicPenetrationMod, TargetVar = "Owner", Delta = 15 } },
  } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3151},
            DestVar = "Counted" } },
        { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELL }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ZephyrsLamentBurn",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 2.9, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
          { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELLAOE }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ZephyrsLamentBurn",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 2.9, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
          { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELLPERSIST }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ZephyrsLamentBurn",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 2.9, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
