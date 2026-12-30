-- NOT RETAIL. The 3.12 record of this monster (DATA/Characters/LesserWraith/LesserWraith.inibin) gives 15 experience. Its 1.0.0.132
-- character script takes 11 off when it spawns, which left 4. The V3.10a notes fix that ("granting less experience than intended (4 instead
-- of 15)"), and 3.12 replays pay 15.06 for a wraith of the first camp. The 3.12 script ships without code and the 132 one runs, so this
-- patch sets the delta to 0.
Patches = {
  { Global = "CharOnActivateBuildingBlocks", Function = "BBIncPermanentExpReward", Where = { Delta = -11 }, Set = { Delta = 0 } },
}
