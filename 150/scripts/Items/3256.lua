-- NOT RETAIL. Sorcerer's Shoes - Captain (3.12). "+15 Magic Penetration" (not unique). Captain: allied champions who move towards the
-- holder gain 8% movement speed and nearby allied minions 20% (wiki, 2013). Its buff in no 3.12 replay: names from the 3.12 client; the
-- radius, 1200, is the record's EffectRadius.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMagicPenetrationMod, TargetVar = "Owner", Delta = 15 } },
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
