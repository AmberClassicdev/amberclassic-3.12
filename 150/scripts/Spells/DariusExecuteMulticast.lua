-- NOT RETAIL: written by hand (the client ships this script without code).
-- The window in which Darius may cast Noxian Guillotine again (12 s, patch notes V3.03). When it ends the spell is on its full cooldown less the time
-- since the first kill of the window. 3.12 replays, cooldown reduction 3%: 116.4 s became 112.63 s after 3.89 s and 104.57 s after 12.20 s,
-- 97.0 s became 85.17 s after 12.20 s, and 77.6 s became 58.16 s after 20.06 s with one renewal: (cooldown - time) x (1 - reduction).
-- Cooldown by rank: 120/100/80 s (client record, patch notes V3.03).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTime, Params = { DestVar = "StartTime", DestVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "Cooldown", SrcValueByLevel = { 120, 100, 80 } } },
  { Function = BBGetTime, Params = { DestVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "StartTime", Src2VarTable = "InstanceVars", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "Elapsed" } },
  { Function = BBMath, Params = { Src1Var = "Cooldown", Src1Value = 0, Src2Var = "Elapsed", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "Cooldown" } },
  { Function = BBMath, Params = { Src1Var = "Cooldown", Src1Value = 0, Src2Value = 0, MathOp = MO_MAX, DestVar = "Cooldown" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownMod" } },
  { Function = BBMath, Params = { Src1Var = "CooldownMod", Src1Value = 0, Src2Value = 1, MathOp = MO_ADD, DestVar = "CooldownMod" } },
  { Function = BBMath, Params = { Src1Var = "Cooldown", Src1Value = 0, Src2Var = "CooldownMod", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "Cooldown" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 3, Src = 0, SrcVar = "Cooldown", BroadcastEvent = false } },
}
