-- NOT RETAIL. ViktorChaosStorm (1.0.0.132 script): the server plays Spell4_BotUnder with every cast (3.12 replays, 6 of 6, flags 0x14).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell4_BotUnder", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false, Riot312Bit16 = true } },
  } },
}
