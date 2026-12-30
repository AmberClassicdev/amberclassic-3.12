-- NOT RETAIL. Pounce (1.0.0.132 script). 3.11 replays: the jump is flat (gravity 0, 570 of 572) and faster than the script's 900 (939 to 947,
-- 944 in the median). No patch note gives it; no 3.12 replay has Nidalee, and the notes of 3.12 do not name the spell.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Speed = 944, Gravity = 0 } },
}
