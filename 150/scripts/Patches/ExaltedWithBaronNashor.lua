-- NOT RETAIL. ExaltedWithBaronNashor (1.0.0.132 script) on the 1.0.0.150 protocol: the pulse effect of its heal every 5 s
-- (InnervatingLocket_itm.troy) is gone. The 132 stub preloads it, the 150 stub preloads nashor_rune_buf.troy alone, and Riot's server
-- never sent it (1.0.0.150/151 replays: 113 adds of the buff, 157 nashor_rune_buf, 0 InnervatingLocket_itm).
-- 3.11 to 3.13 replays: the health is regeneration in the hero's statistics, 0.6 % of the maximum health a second (188 of 210 heroes; 3 % every
-- 5 s as before), not a heal every 5 s.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBExecutePeriodically", Count = 1, Blocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.006, DestVar = "HealthInc", MathOp = MO_MULTIPLY } },
    { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 0, DeltaVar = "HealthInc" } },
  } },
}
