-- NOT RETAIL. Mastery 632, Relentless (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: a 30% slow (Exhaust) leaves 0.722 of the speed at one point and 0.745 at two. The server applies the share where
--   it adds up the slows (MovementSpeedCalculator).
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryRelentlessAmt", SrcValueByLevel = { 0.075, 0.15 }, DestVarTable = "AvatarVars" } },
}
