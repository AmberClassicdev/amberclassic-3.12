-- NOT RETAIL. Fleet of Foot also comes from her Boomerang Blade and Ricochet hitting enemy champions (patch notes V3.6).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Append = { { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "SivirPassiveSpeed", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } } } },
}
