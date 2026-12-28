-- NOT RETAIL. NullLance (1.0.0.132 script, Kassadin's Q): the silence is Effect2 of the 3.12 spell data (1 to 2.6 seconds; 1 to 2 on The Crystal Scar).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplySilence", Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Silence312", Effect = 2 } } },
    Remove = { "DurationByLevel" }, Set = { Duration = 0, DurationVar = "Silence312" } },
}
