-- NOT RETAIL. SummonerExhaustDebuff, the -10 Armor and Magic Resist of Exhaust with Summoner's Wrath, under its 3.12 name; the blocks are
--   those of ExhaustDebuff in 1.0.0.132.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "ArmorMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, SourceVar = "Attacker", TargetVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", DeltaVar = "ArmorMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", DeltaVar = "ArmorMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}
