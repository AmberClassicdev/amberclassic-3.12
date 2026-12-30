-- NOT RETAIL: written for Amberline (150/scripts/README.md). The 3.12 stub of SkarnerImpale preloads this name and ships no code. An Impale whose
-- target left its reach during the cast time is given back. Riot's 3.10 replay (Impale has no change in the notes between V1.0.0.150 and V4.2),
-- the only such cast in about 90: the target dashed to about 600; the 125 mana were paid at the cast frame and back 0.25 to 0.35 s later, the cooldown
-- was set to 0.25 at 0.529 s from the cast's start (without the ready-voice bit), and Skarner cast Impale again 1.37 s after the first. Riot's client was told of no buff.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
}
-- A buff ends on its holder's quarter-second pass; the delay is counted here.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.24, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "Cost", DeltaVarTable = "InstanceVars", PARType = PAR_MANA } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { Src = 0.25, SlotNumber = 3, SlotType = SpellSlots, SpellbookType = SPELLBOOK_CHAMPION,
      OwnerVar = "Owner", BroadcastEvent = false, ReadyVoice312 = false } },
}
