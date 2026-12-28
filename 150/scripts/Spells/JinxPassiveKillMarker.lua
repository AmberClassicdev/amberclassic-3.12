-- NOT RETAIL: written for Amberline (150/scripts/README.md). A champion or a turret Jinx damaged less than 3 s ago.
PersistsThroughDeath = true
BuffOnDeathBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Jinx" } },
  { Function = BBIf, Params = { Src1Var = "Jinx", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Jinx", AttackerVar = "Jinx", BuffName = "JinxPassiveKill",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 4,
        BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
