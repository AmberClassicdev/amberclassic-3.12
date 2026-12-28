-- NOT RETAIL. LuxLightstrikeKugel, Lux's Lucent Singularity (1.0.0.132 script), with the 1.0.0.135 change (Lux's patch history on the League of
-- Legends wiki): "Cooldown start changed to on-cast from upon detonation" (and "Cooldown increased to 10 seconds from 9", the LSCooldown row;
-- 150 data Cooldown 10). In 132 the slot's cooldown was set at the detonation to the full LSCooldown x (1 + cooldown reduction). Here the cast
-- time is kept (a SelfExecute hook, which the 132 script lacks) and the detonation sets what is left of that cooldown counted from the cast,
-- at least 0. Not done: "Grants vision while in flight" (no source for the bubble's size).
-- The 132 script adds its own buff (no BuffName) as BUFF_Internal; Riot's 1.0.0.150 server sent LuxLightstrikeKugel as BUFF_CombatEnchancer (type 2,
-- hidden byte clear, 5 s: 543 adds in Riot's 1.0.0.151 replays). A BUFF_Internal buff never reaches the 150 client, so the add carries Riot's type.
-- The 132 file's torch LuxLightstrike_mis.troy stayed on Lux while the singularity stood: Riot's server sent that effect only unbound, at the
-- singularity (1.0.0.150/151 replays: 588 of 588), so the slot is turned off.
-- The second press (LuxLightstrikeToggle, the detonation) costs nothing on Riot's server: mana 0 in 500 of 500 cast answers of the 1.0.0.151
-- replays, while its 150 record holds the first press's cost. The slot's cost is lowered to 0 as long as the singularity stands, the way
-- the shipped scripts do it (DeathDefiedBuff: BBSetPARCostInc -150).
-- Patch notes V3.8: the slow of the light lasts 0.25 seconds and the detonation applies it too; 0.3 seconds in the 3.12 replays (427 of 427).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
      { Function = BBSetPARCostInc, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 2, SlotType = SpellSlots, Cost = -150, PARType = PAR_MANA } },
    } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
      { Function = BBSetPARCostInc, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 2, SlotType = SpellSlots, Cost = 0, PARType = PAR_MANA } },
    } },
  { Global = "AutoBuffActivateEffect", Value = "" },
  { Global = "SpellOnMissileEndBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = "BUFF_Internal" },
    Set = { BuffType = BUFF_CombatEnchancer, BuffName = "LuxLightstrikeKugel" } },
  { Global = "SelfExecuteBuildingBlocks", Append = {
      { Function = BBGetTime, Params = { DestVar = "LuxECastAt", DestVarTable = "CharVars" } },
    } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetSlotSpellCooldownTimeVer2", Where = { SrcVar = "NewCooldown" },
    Before = {
      { Function = BBGetTime, Params = { DestVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "LuxECastAt", Src2VarTable = "CharVars", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "Elapsed" } },
      { Function = BBMath, Params = { Src1Var = "NewCooldown", Src1Value = 0, Src2Var = "Elapsed", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "NewCooldown" } },
      { Function = BBMath, Params = { Src1Var = "NewCooldown", Src1Value = 0, Src2Value = 0, MathOp = MO_MAX, DestVar = "NewCooldown" } },
    } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Slow" }, Count = 1, Set = { BuffAddType = BUFF_REPLACE_EXISTING, Duration = 0.3 } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LuxIlluminatingFraulein" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValueByLevel = { -0.2, -0.24, -0.28, -0.32, -0.36 } } },
    { Function = BBSetVarInTable, Params = { DestVar = "AttackSpeedMod", DestVarTable = "NextBuffVars", SrcValue = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "Slow", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0.3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
