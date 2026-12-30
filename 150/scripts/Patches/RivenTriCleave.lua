-- NOT RETAIL. RivenTriCleave (1.0.0.132 script). 3.12 replays: the dashes of the first two strikes are flat (gravity 0); the third
-- keeps its gravity of 75 (262).
-- Speeds: over the full 225 units the first two strikes run at 780 and the third at 567 (707 and 317 strikes, 3.11 and 3.12 alike), where the
-- script's 825 and 900 gave 675 and 540. No patch note gives them; 953 and 945 are the script speeds that yield the measured ones.
-- Walls (Riot312BrokenWings, MovementSystem.BrokenWingsLanding): V3.8 lets the third strike go through some terrain, V3.10a says only the third can.
-- In the 3.11 to 3.12 replays the first two stop before a wall, and the third crosses it when its far side is within reach (13 crossings).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Where = { Gravity = 15 }, Count = 2, Set = { Speed = 953, Gravity = 0, Riot312BrokenWings = "Stop" } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Where = { Gravity = 75 }, Count = 1, Set = { Speed = 945, Riot312BrokenWings = "Leap" } },
}
