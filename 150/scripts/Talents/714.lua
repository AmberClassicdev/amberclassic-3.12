-- NOT RETAIL. Mastery 714, Improved Recall (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Not measured in a replay: the release keeps the buff MasteryImprovedRecallBuff of 1.0.0.132 (mastery 414), and RecallImproved channels 7
--   seconds in its own data.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "MasteryImprovedRecallBuff" }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryImprovedRecallBuff", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
  } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "masteryimprovedrecallbuff" } },
}
