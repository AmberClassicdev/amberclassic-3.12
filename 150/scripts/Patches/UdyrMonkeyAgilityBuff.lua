-- NOT RETAIL. UdyrMonkeyAgilityBuff (1.0.0.132 script) with the V3.5 change to Monkey's Agility: "Now grants 5 movement speed per stack".
-- Each stack runs this hook.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
      { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 5 } },
  } },
}
