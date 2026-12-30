-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Lunge: Fiora dashes at the target enemy (FioraQLunge, stopping 60 short of its centre) and deals Effect1
-- (40/65/90/115/140) + Coefficient (0.6) bonus attack damage physical damage when she arrives within 250 of it. Within Effect2 (4) s
-- (FioraQCD) she may lunge once more at no cost; the cooldown starts after the second lunge or when the window closes.
-- The dash is Irelia's Bladesurge renamed (see FioraQLunge), so its speed is a base + her move speed with the gap between the two bodies as ideal
-- distance. Riot's servers (replays 1.0.0.149, 151 and 152) stopped her 58 to 64 from the target's centre. The base is 1200: the 23 Lunges sent
-- when the bodies already touched, where the gap no longer scales the speed, are all at 1200 + her move speed. The same reading gives Irelia's
-- 1400 and Akali's 1600, the numbers in their scripts. No replay of 1.0.0.150 itself has a Fiora.
-- Reconstruction: the 250 is the RiotZed 4.17 kit's choice; the slot costs nothing during the window (3.11 to 3.13 replays: the cost factor -1 with the first
-- lunge and 0 when FioraQCD ends, 145 of 145), so she needs no mana for the second one.
-- The first lunge leaves the slot a 0.10 s cooldown there (145 of 145).
TargetExecuteBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", BuffName = "FioraQCD", AttackerVar = "Owner" }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "FioraQCD", ResetDuration = 0 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Window", Effect = 2 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "FioraQCD", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_CombatEnchancer, Duration = 0, DurationVar = "Window", MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 0, Src = 0.1, BroadcastEvent = false } },
    { Function = BBSetPARMultiplicativeCostInc, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 0, SlotType = SpellSlots, Cost = -1, PARType = PAR_MANA } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1 } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1 } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "BonusAD" } },
  { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "Bonus" } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, MathOp = MO_ADD, DestVarTable = "NextBuffVars", DestVar = "Damage" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "TargetPos", SrcVar = "TargetPos" } },
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MoveSpeed" } },
  { Function = BBMath, Params = { Src1Var = "MoveSpeed", Src1Value = 0, Src2Value = 1200, MathOp = MO_ADD, DestVarTable = "NextBuffVars", DestVar = "DashSpeed" } },
  { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Target", DestVarTable = "NextBuffVars", DestVar = "Distance" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Target", BuffName = "FioraQLunge", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Internal, Duration = 2, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
}
