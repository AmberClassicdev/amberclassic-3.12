-- NOT RETAIL. ZhonyasRing, the buff of Rabadon's Deathcap (1.0.0.132 script). It divides the Ability Power by 1.04 when the champion has
--   Archmage. On 3.12 replays (12 purchases) the total is 1.30 x without Archmage and 1.3677 x with its four points, which leaves no room
--   for that division (see MasteryBlastBuff.lua).
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBMath", Where = { Src2Value = 1.04 }, Set = { Src2Value = 1 } },
}
