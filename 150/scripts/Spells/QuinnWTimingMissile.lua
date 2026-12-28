-- NOT RETAIL: written for Amberline (150/scripts/README.md). The 0.11 s of Valor's dive (an empty missile from Quinn to 150 beside her,
-- Riot): the mark comes at its end.
SpellOnMissileEndBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "QuinnPrey", SrcVarTable = "CharVars" } },
  { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "QuinnRtimeout" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "QuinnW",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 4.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "QuinnW_Cosmetic",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 4.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
