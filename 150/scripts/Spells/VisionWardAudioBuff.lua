-- NOT RETAIL. VisionWardAudioBuff: Riot's 3.12 replays send it on every ward, from the ward itself, hidden, 25000 seconds. The client's
-- stub is empty.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}
