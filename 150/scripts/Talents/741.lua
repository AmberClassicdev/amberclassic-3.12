-- NOT RETAIL. Mastery 741, Wealth (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases starting
--   gold by 25 | Increases starting gold by 50".
-- Checked on 3.12 replays: +25 and +50 starting gold. MasteryHoardBuff is the 1.0.0.132 buff of mastery 442, still in the 3.12 release.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "GoldAmount", SrcValueByLevel = { 25, 50 } } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryHoardBuff", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
}
