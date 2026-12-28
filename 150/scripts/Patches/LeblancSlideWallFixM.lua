-- NOT RETAIL. LeblancSlideWallFixM (1.0.0.132 script) puts Distortion on cooldown when the return window ends. Patch notes V3.9: the cooldown
-- starts on cast. 3.12 replays: the cooldown sent at the return is the full one less the time since the cast (24.32 s became 23.120 s after 1.231 s, 34.4 s became 32.324 s after 2.048 s).
-- The buff is added by the cast, so its start is the cast time.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", New = true, Value = {
    { Function = BBGetTime, Params = { DestVar = "CastTime", DestVarTable = "InstanceVars" } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetSlotSpellCooldownTimeVer2", Count = 1, Before = {
    { Function = BBGetTime, Params = { DestVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "CastTime", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "SinceCast", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "CooldownPerc", Src1Value = 0, Src2Var = "SinceCast", Src2Value = 0, DestVar = "CooldownPerc", MathOp = MO_SUBTRACT } },
  } },
}
