-- NOT RETAIL. 3.12.0.258 (the 1.0.0.132 script runs; the 3.12 client ships no code): a turret grows by 4 attack damage, 1 armor and 1 magic resist a
-- minute, not 6 / 1.5 / 1.5, and takes the first step when the buff arrives. Riot's 3.12.0.258 replays, 22 turrets in each of four matches: outer
-- 152 + 4 at 0:01 to + 32, inner from 8:01 to + 80, inhibitor and nexus from 8:01 to + 120. The outer turrets gain no armor (V3.10: "Outer turrets no
-- longer gain armor over the first 8 minutes of the game"): they are the ones holding OuterTurretBonus.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncPermanentStat", Where = { Stat = "IncPermanentFlatPhysicalDamageMod" }, Set = { Delta = 4 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncPermanentStat", Where = { Stat = "IncPermanentFlatSpellBlockMod" }, Set = { Delta = 1 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncPermanentStat", Where = { Stat = "IncPermanentFlatArmorMod" }, Blocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "OuterTurretBonus" }, SubBlocks = {
      { Function = "Matched", Set = { Delta = 1 } },
    } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 4 } },
    { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatSpellBlockMod, TargetVar = "Owner", Delta = 1 } },
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "OuterTurretBonus" }, SubBlocks = {
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = 1 } },
    } },
  } },
}
