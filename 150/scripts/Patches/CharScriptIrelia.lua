-- NOT RETAIL. CharScriptIrelia (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the passive part of Hiten Style is an Aura (77 adds, replays of 3.11 and 3.12).
-- IreliaHitenStyle is hidden from the buff bar (3.11 replays, 31 of 31; no 3.12 replay has her).
-- Ionian Fervor, patch notes V3.01: 10/25/40% tenacity (0.19, 0.325 and 0.46 in the 3.11 replays with the 10% of her mastery), a stat that the shared
-- rule of APBonusDamageToTowers.lua reads. The 132 block cut silences and blinds to 0.3 s: it multiplied them by a variable it never sets.
-- Ionian Fervor counts the enemies at every update of her buffs (0.26 s, 3.11 to 3.13 replays: 18 500 counts in 5 games), not once a second.
Patches = {
  { Global = "BuffOnAllowAddBuildingBlocks", Value = {} },
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Function = "BBExecutePeriodically", Count = 1, Set = { TimeBetweenExecutions = 0.25 } },
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Append = {
    { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CCReduction", Src2VarTable = "CharVars", Src2Value = 0, DestVar = "Tenacity", MathOp = MO_SUBTRACT } },
    { Function = BBIncStat, Params = { Stat = IncPercentHardnessMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Tenacity" } },
  } },
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "IreliaHitenStyle" }, Count = 1, Set = { BuffType = BUFF_Aura, IsHiddenOnClient = true } },
}
