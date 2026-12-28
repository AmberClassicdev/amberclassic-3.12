-- NOT RETAIL. JarvanIVDragonStrikePH2 (1.0.0.132 script), the knock-up of Dragon Strike through the standard. 3.12 replays, 181 units: 75
-- units at 100, gravity 20, their facing kept (0.75 s in the air). The shipped script threw them 50 to 100 units at 1.4 times that, gravity 25
-- (0.71 s), and turned them along the throw.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBGetRandomPointInAreaUnit", Count = 1, Set = { Radius = 75, InnerRadius = 75 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Speed = 100, Gravity = 20, IdealDistance = 75,
      MovementOrdersFacing = KEEP_CURRENT_FACING } },
}
