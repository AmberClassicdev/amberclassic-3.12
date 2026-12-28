-- NOT RETAIL. Mastery 542, Brute Force (3.12). The 3.12 release ships this script without code. Client text, point by point: "+1.5 Attack
--   Damage | +3 Attack Damage".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 1.5, 3 } } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
