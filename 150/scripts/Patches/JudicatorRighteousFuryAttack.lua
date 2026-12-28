-- NOT RETAIL. JudicatorRighteousFuryAttack, Righteous Fury (E) (1.0.0.132 script) with the V3.9 change: "AoE effect no longer affects towers".
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBForEachUnitInTargetArea", Where = { Range = 300 }, Count = 1,
    Set = { Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes " } },
}
