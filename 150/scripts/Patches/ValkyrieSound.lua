-- NOT RETAIL. ValkyrieSound (1.0.0.132 script). 3.11 to 3.13 replays: 300 more movement speed while Valkyrie lasts, before the caps on speed
-- (195 with boots of 45, 217.5 without, 205 at 350).
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 300 } },
  } },
}
