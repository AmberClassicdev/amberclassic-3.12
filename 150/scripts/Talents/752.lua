-- NOT RETAIL. Mastery 752, Intelligence (3.12). The 3.12 release ships this script without code. Client text, point by point: "+2% Cooldown
--   Reduction | +4% Cooldown Reduction | +6% Cooldown Reduction".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { -0.02, -0.04, -0.06 } } },
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
