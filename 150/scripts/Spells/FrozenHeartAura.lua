-- NOT RETAIL. FrozenHeartAura, the slowed attacks of Frozen Heart (3.12 client text: 20%). One counts, whoever holds the item.
-- FrozenHeartAuraCosmetic is the icon Riot's 3.12 replays show on champions.
OnBuffActivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "FrozenHeartAuraCosmetic",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "FrozenHeartAuraCosmetic",
      ResetDuration = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeAttackSpeedMod, TargetVar = "Owner", Delta = -0.2 } },
}
