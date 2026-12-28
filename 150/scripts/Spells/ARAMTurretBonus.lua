-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships ARAMTurretBonus with its name (Magical Sight) and icon only. Riot's 3.11 ARAM replays, the
-- eight lane turrets of three matches: 6 attack damage, 1 armor and 1 magic resist at 0:01, then the same every 60 s up to 48 / 8 / 8 at 7:01; the buff
-- (internal, 480 s) ends at 8:00 and the bonus stays. No ARAM replay of 3.12 is at hand; the V3.12 notes name no change of these turrets.
BuffName = "Magical Sight"
BuffTextureName = "096_Eye_of_the_Observer.dds"
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Steps", DestVarTable = "InstanceVars", SrcValue = 1 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 6 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = 1 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatSpellBlockMod, TargetVar = "Owner", Delta = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 60, TrackTimeVar = "LastStep", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Value2 = 8, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Steps", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 6 } },
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = 1 } },
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatSpellBlockMod, TargetVar = "Owner", Delta = 1 } },
    } },
  } },
}
