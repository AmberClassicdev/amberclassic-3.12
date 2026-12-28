-- NOT RETAIL. MasteryPickpocketCD, the buff of mastery 751, Pickpocket (3.12). The release ships its name and icon only. 3.12 replays:
--   visible, 5 seconds, the first tooltip number is the gold gained since the start of the game.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "TotalGold", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "TotalGold", ValueVarTable = "InstanceVars", Index = 1 } },
}
