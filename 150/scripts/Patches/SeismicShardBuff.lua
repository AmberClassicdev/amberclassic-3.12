-- NOT RETAIL. SeismicShardBuff (1.0.0.132 script: the slow on the unit Seismic Shard hits, whose BuffOnUpdateStats also gave Malphite the speed
-- it takes). 3.12 replays: Malphite carries the speed himself, in a buff named SeismicShard, 4 s whatever the slow lasts (Patches/SeismicShard.lua).
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncFlatMovementSpeedMod", TargetVar = "Attacker" }, Count = 1, Blocks = {} },
}
