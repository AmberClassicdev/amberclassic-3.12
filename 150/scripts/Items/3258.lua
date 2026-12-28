-- NOT RETAIL. Sorcerer's Shoes - Distortion (3.12). "+15 Magic Penetration" (not unique). Distortion: Flash, Ghost and Teleport cooldowns
-- are reduced by 25%: ItemSummonerCooldown.cs.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMagicPenetrationMod, TargetVar = "Owner", Delta = 15 } },
}
