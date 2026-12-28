-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ragnarok (R), 3.12.0.258: disables go and are refused for Effect2 s, in which
-- Olaf gains Effect3 attack damage and loses OlafRagnarokPassiveBuff's part (Riot = the 3.12 replay with Olaf (one game). armor 76 to 66,
-- attack damage +40). He runs with Spell2 and is a tenth larger (Riot).
-- Buff type 22 is the charm (AhriSeduce in the 3.12 replays), written as a number: its script constant has had two names.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 2, SpellName = "OlafRagnarok", LevelVar = "Level" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "OlafRagnarok",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Extra", DestVarTable = "InstanceVars", Effect = 3, SpellName = "OlafRagnarok",
      LevelVar = "Level" } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Stun } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = 22 } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Fear } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Sleep } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Snare } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Slow } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Taunt } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Polymorph } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Silence } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Suppression } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Blind } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Flee } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Knockup } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Knockback } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell2", OwnerVar = "Owner" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_ragnorok_enraged.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncScaleSkinCoef, Params = { Scale = 0.1, OwnerVar = "Owner" } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Extra",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = 22, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Polymorph, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Silence, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Suppression, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Blind, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Flee, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockup, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockback, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Ragnarok" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
}
