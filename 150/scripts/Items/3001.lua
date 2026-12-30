-- NOT RETAIL. Abyssal Scepter (3.12). Client text of 3.12: "[client text]" Buffs and
-- durations: Riot's 3.12 replays. Radius 700 (the record's EffectRadius; wiki, 2013).
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.9, TrackTimeVar = "LastAura", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "MagicResistanceMod", DestVarTable = "NextBuffVars", SrcValue = -20 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AbyssalScepterAuraSelf",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
          Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", BuffNameFilter = "AbyssalScepterAura",
          InclusiveBuffFilter = false }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "AbyssalScepterAura",
            BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1,
            Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
