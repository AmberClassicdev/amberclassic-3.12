-- NOT RETAIL. MasterAttackSpeedBuff, the buff of mastery 551, Frenzy (3.12). Its name is the one Talents/551 preloads in the release, which
--   does not ship the script. Client text: "[client text]". 3.12 replays: visible,
--   type 2 (BUFF_CombatEnchancer), 2 seconds, +0.10 attack speed.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.1 } },
}
