-- NOT RETAIL. Mastery 622, Resistance (3.12). The 3.12 release ships this script without code. Client text, point by point: "+2 Magic
--   Resist | +3.5 Magic Resist | +5 Magic Resist".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 2, 3.5, 5 } } },
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
