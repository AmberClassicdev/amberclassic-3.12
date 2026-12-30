-- DisconnectTimer (1.0.0.132 script): +1000 Magic Resist to the champion of a player gone for 60 seconds. 3.12 gives as much Armor: eight
-- players in seven replays, two of them 3.12 and the others one or more patches away (both statistics go up together, 60 seconds after the champion turned back to its base); patch notes
-- V3.7: "the same bonus Magic Resistance/Armor that disconnected players receive".
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncFlatSpellBlockMod" }, Count = 1, Before = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 1000 } },
  } },
}
