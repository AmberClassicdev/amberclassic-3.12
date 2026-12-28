-- NOT RETAIL. OdinRecallImproved (1.0.0.132 script): teleportarrive.troy stays where the champion lands: no unit, the champion as its target, as in the
-- Crystal Scar replays (Recall.lua).
Patches = {
  { Global = "ChannelingSuccessStopBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "teleportarrive.troy" }, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Arrived312" } },
    { Function = "Matched", Set = { BindObjectVar = "Nothing", PosVar = "Arrived312" } },
  } },
}
