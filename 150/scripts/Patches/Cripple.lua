-- NOT RETAIL. Cripple (1.0.0.132 script; Warden's Mail and Randuin's Omen in 3.12). 3.11 to 3.13 replays: 15 % of the whole attack speed is lost
-- (508 of 532 changes), not 15 points of the bonus.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = IncPercentAttackSpeedMod }, Count = 1,
    Set = { Stat = IncPercentMultiplicativeAttackSpeedMod } },
}
