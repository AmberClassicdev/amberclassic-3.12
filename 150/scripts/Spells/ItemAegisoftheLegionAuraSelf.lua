-- NOT RETAIL. ItemAegisoftheLegionAuraSelf, the Legion aura of Aegis of the Legion and Locket of the Iron Solari on the holder (3.12 client
-- text: +20 Magic Resist and +10 Health Regen per 5 seconds).
AutoBuffActivateEffect = "Aegis_buf.troy"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = 20 } },
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 2.0 } },
}
