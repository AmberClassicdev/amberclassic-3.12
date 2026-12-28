-- NOT RETAIL. MasteryBlastBuff, the buff of Archmage (1.0.0.132 script, mastery 553 in 3.12). With Rabadon's Deathcap the script takes the
--   item's share out of the Ability Power it reads. On 3.12 replays (12 purchases, all at four points) the Ability Power settles at 1.3677
--   x the flat amount, which a divisor of 1.25 gives; the script's 1.3 gives 1.365. Fewer points were not seen with the item.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBMath", Where = { Src2Value = 1.3 }, Set = { Src2Value = 1.25 } },
}
