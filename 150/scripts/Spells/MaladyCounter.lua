-- NOT RETAIL. MaladyCounter, the magic resist Wit's End takes from its target (3.12 client text: 5 for each of 5 stacks).
CastingBreaksStealth = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = false
NotSingleTargetSpell = true
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = -5 } },
}
