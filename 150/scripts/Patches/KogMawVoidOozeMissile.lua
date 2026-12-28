-- NOT RETAIL. KogMawVoidOozeMissile (1.0.0.132 script, which still runs on 1.0.0.150) with the gameplay globals of the 1.0.0.150 release's own stub of
-- this script: DoesntBreakShields = true. The stub ships no code, but it does set these, and the 1.0.0.132 script does not.
-- The ooze slows for 0.3 seconds, renewed every 0.25 (patch notes V3.8), and the missile itself for 1 second (3.12 replays).
Patches = {
  { Global = "DoesntBreakShields", Value = true, New = true },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "KogMawVoidOozeSlow" }, Count = 1, Set = { Duration = 0.3 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
    { Function = BBSetVarInTable, Params = { DestVar = "SlowPercent", DestVarTable = "NextBuffVars", SrcValueByLevel = { -0.28, -0.36, -0.44, -0.52, -0.6 } } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "KogMawVoidOozeSlow", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
