-- NOT RETAIL. UPGRADE!!!, Heimerdinger's R (1.0.0.132 script): Riot's 3.12 server plays Spell3 over 0.75 s with every cast (replays, 9 of 9).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell3", ScaleTime = 0.75, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
  } },
}
