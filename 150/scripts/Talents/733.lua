-- NOT RETAIL. Mastery 733, Vampirism (3.12). The 3.12 release ships this script without code. Client text, point by point: "Grants 1%
--   Lifesteal and Spellvamp | Grants 2% Lifesteal and Spellvamp | Grants 3% Lifesteal and Spellvamp".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.01, 0.02, 0.03 } } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
  { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
