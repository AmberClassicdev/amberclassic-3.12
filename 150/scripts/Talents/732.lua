-- NOT RETAIL. Mastery 732, Runic Affinity (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the red and blue buffs last 180 seconds instead of 150; Baron is not changed. MonsterBuffs is the marker of
--   1.0.0.132 (mastery 434) the monster scripts read.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MonsterBuffs", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
}
