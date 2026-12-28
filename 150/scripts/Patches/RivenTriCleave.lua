-- NOT RETAIL. RivenTriCleave (1.0.0.132 script). 3.12 replays: the dashes of the first two strikes are flat (567, gravity 0); the third
-- keeps its gravity of 75 (262).
-- Walls (Riot312BrokenWings, MovementSystem.BrokenWingsLanding): V3.8 lets the third strike go through some terrain, V3.10a says only the third can.
-- In the 3.11 to 3.12 replays the first two stop before a wall, and the third crosses it when its far side is within reach (13 crossings).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Where = { Gravity = 15 }, Count = 2, Set = { Gravity = 0, Riot312BrokenWings = "Stop" } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Where = { Gravity = 75 }, Count = 1, Set = { Riot312BrokenWings = "Leap" } },
}
