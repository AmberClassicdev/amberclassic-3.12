-- NOT RETAIL. BushwhackDamage (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the two sights last Effect3 seconds of Bushwhack (12; 6 on The Crystal Scar and the Twisted Treeline) and stay when the 2.5 s of damage end.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBAddUnitPerceptionBubble", Count = 2, Before = {
    { Function = BBGetSpellEffect, Params = { DestVar = "SightTime312", Effect = 3, SpellName = "Bushwhack" } },
  }, Set = { Duration = 0, DurationVar = "SightTime312" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBRemovePerceptionBubble", Count = 2, Blocks = {} },
}
