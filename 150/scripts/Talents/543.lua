-- NOT RETAIL. Mastery 543, Mental Force (3.12). The 3.12 release ships this script without code. Client text, point by point: "+2 Ability
--   Power | +4 Ability Power | +6 Ability Power".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 2, 4, 6 } } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
