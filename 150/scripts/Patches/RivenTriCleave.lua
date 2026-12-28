-- NOT RETAIL. RivenTriCleave (1.0.0.132 script). 3.12 replays: the dashes of the first two strikes are flat (567, gravity 0); the third
-- keeps its gravity of 75 (262).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Where = { Gravity = 15 }, Count = 2, Set = { Gravity = 0 } },
}
