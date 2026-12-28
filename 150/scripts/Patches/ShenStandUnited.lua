-- NOT RETAIL. ShenStandUnited (1.0.0.132 script) with the 1.0.0.134 change "Channel time increased to 3 seconds from 2.5" (patch notes
-- 1.0.0.134; Shen's patch history on the League of Legends wiki; the 150 tooltip: "After channeling for @Effect3Amount@ seconds", Effect3 = 3).
-- The engine reads the channel time from the script's ChannelDuration global. The shield's numbers and duration are rows (BbScriptOverrides.Line150.StoZ.cs).
-- Patch notes V3.10a: "Can now be interrupted by root effects". The buff he holds while he channels ends the channel when an enemy roots him.
Patches = {
  { Global = "ChannelDuration", Value = 3 },
  { Global = "BuffOnAllowAddBuildingBlocks", New = true, Value = {
    { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBStopChanneling, Params = { CasterVar = "Owner", StopCondition = ChannelingStopCondition_Cancel, StopSource = ChannelingStopSource_StunnedOrSilencedOrTaunted } },
    } },
    } },
  } },
}
