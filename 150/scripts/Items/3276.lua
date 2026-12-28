-- NOT RETAIL. Ionian Boots of Lucidity - Captain (3.12). "UNIQUE Passive: +15% Cooldown Reduction". Captain: allied champions who move
-- towards the holder gain 8% movement speed and nearby allied minions 20% (wiki, 2013). Its buff in no 3.12 replay: names from the 3.12
-- client; the radius, 1200, is the record's EffectRadius.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3158, 3275, 3276, 3277, 3278, 3279}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.15 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastCaptain",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
          Flags = "AffectFriends AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "BootsCaptainSpeed",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0.75, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
