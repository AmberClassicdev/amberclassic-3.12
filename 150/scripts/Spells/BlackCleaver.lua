-- NOT RETAIL. BlackCleaver, the armor The Black Cleaver takes (3.12 client text: 5% for each of 5 stacks). Riot's 3.12 replays: 4 seconds.
-- The five stacks are the target's, whoever adds them (wiki, 2013).
AutoBuffActivateEffect = "BlackCleave_itm.troy"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentArmorMod, TargetVar = "Owner", Delta = -0.05 } },
}
