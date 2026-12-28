-- NOT RETAIL. The armor reduction lasts what is left of the fire: 5 seconds for a unit in it at the start, less for one that walks in, one add per unit (3.12 replays, 374 adds).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SpiritFireArmorReduction" }, Count = 1, Set = { Duration = 5 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SpiritFireArmorReduction" }, Count = 1, Blocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Attacker", BuffName = "SpiritFireArmorReduction" }, SubBlocks = {
      { Function = BBGetBuffRemainingDuration, Params = { DestVar = "Left312", TargetVar = "Owner", BuffName = "SpiritFireAoE" } },
      { Function = "Matched", Set = { Duration = 0, DurationVar = "Left312" } },
    } },
  } },
}
