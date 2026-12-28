-- NOT RETAIL. Mastery 553, Archmage (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases
--   Ability Power by 1.25% | Increases Ability Power by 2.5% | Increases Ability Power by 3.75% | Increases Ability Power by 5%".
-- Checked on 3.12 replays: x 1.0125 to x 1.05. MasteryBlastBuff is the 1.0.0.132 buff of mastery 253, still in the 3.12 release
--   (Patches/MasteryBlastBuff.lua for the case of Rabadon's Deathcap).
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "MasteryBlastBuff" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
    { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "PercentMod", SrcValueByLevel = { 0.0125, 0.025, 0.0375, 0.05 } } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryBlastBuff", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
  } },
}
