-- NOT RETAIL. SecondSight, Twisted Fate's passive (1.0.0.132 script: 2 gold for each kill, for his whole team). Patch notes V3.10: Loaded Dice, he
-- alone gains 1 to 6 gold when he kills a unit: one chance in three for 6, the rest shared evenly by 1 to 5 (13.33% each). 3.12 replay, 122 kills:
-- 15/16/18/15/12/46. There the gold comes about half a second after the kill; here it comes with it.
-- Each chance below is the one left when the lines above it failed.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "BuffOnKillBuildingBlocks", Function = "BBIncGold", Count = 1, Blocks = {
    { Function = BBIf, Params = { Value1 = 0.3333333, CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 6 } },
    } },
    { Function = BBElseIf, Params = { Value1 = 0.2, CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 1 } },
    } },
    { Function = BBElseIf, Params = { Value1 = 0.25, CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 2 } },
    } },
    { Function = BBElseIf, Params = { Value1 = 0.3333333, CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 3 } },
    } },
    { Function = BBElseIf, Params = { Value1 = 0.5, CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 4 } },
    } },
    { Function = BBElse, Params = {  }, SubBlocks = {
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 5 } },
    } },
  } },
}
