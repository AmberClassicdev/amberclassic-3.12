-- NOT RETAIL. Mastery 552, Sunder (3.12). The 3.12 release ships this script without code. Client text, point by point: "+2 Armor
--   Penetration | +3.5 Armor Penetration | +5 Armor Penetration".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 2, 3.5, 5 } } },
  { Function = BBIncStat, Params = { Stat = IncFlatArmorPenetrationMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}
