-- NOT RETAIL. The active of Hextech Sweeper, The Lightbringer and Grez's Spectral Lantern. Client text of 3.12: "[client text]" The mist is the 1.0.0.132 buff HextechSweeperArea.
CastingBreaksStealth = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "HextechSweeper", Src = 60 } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", DestVarTable = "NextBuffVars", SrcVar = "TargetPos" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HextechSweeperArea",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
