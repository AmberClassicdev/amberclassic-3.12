-- NOT RETAIL. FizzKnockup (1.0.0.132 script): the push away from the shark goes at 120 in 3.12 (16 of 16 in the 3.11 to 3.13 replays), over the
-- same 60 units. The 1.0.0.132 script asks for 125 over an ideal 100, which comes out at 75.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Speed = 120, IdealDistance = 60 } },
}
