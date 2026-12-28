-- NOT RETAIL: written for Amberline (150/scripts/README.md). Flay (E), 3.12.0.258. The sweep starts in the cast's own frame (Riot:
-- ThreshEMissile1, from 550 behind him to 525 in front), so CharScriptThresh launches it, not this script.
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Swept", SrcValue = 1 } },
}
