-- Lulu, Whimsy on an enemy: the bolt and the polymorph (see LuluW.lua). NOT RETAIL: written for Amberline.
-- The target shows as LuluSquill, is silenced and disarmed, and loses Effect4 movement speed for 1.25 to 2.25 seconds. Reconstruction (RiotZed
-- 4.17, MIT): the polymorph is a silence that tenacity shortens.
-- The silence is BBSetStatus SetSilenced, as the shipped Silence buff does it: the add then reaches the client with its Global_Silence torch
-- and "Polymorphed" popup (Riot's 1.0.0.150/151 replays: BuffAdd LuluWTwo on 41 of 46 hits). With SetCanCast it was kept on the server.
-- The critter is one of the three the 150 file preloads: LuluSquill, LuluCupcake with Bittersweet Lulu (skin 1), LuluKitty with Wicked
-- Lulu (skin 2); the 150 files do not say which skin has which, the pairing is the one players know. lulu_w_polymorph_01.troy is on the
-- critter's bone "root" (effect and bone preloaded by the 150 file) and plays to its end: Riot's 1.0.0.150/151 servers removed none of 99.
BuffName = nil
TargetExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
  -- 1.25 to 2.25 s, not the 1.5 to 2.5 s of Effect3 (3.12 replays: 1.25 at rank 1 (2), 1.5 at rank 2 (5); 3.11: 1.25 at rank 1 (10)). The tooltip was
  -- wrong until V4.14 ("Tooltip updated to display correct per-rank polymorph duration"); V12.18 gives the five numbers.
  { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcValueByLevel = { 1.25, 1.5, 1.75, 2, 2.25 } } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Slow", SpellName = "LuluW", Effect = 4, LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Slow", Src1Value = 0, Src2Value = -1, DestVar = "Slow", DestVarTable = "NextBuffVars",
      MathOp = MO_MULTIPLY } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "LuluWTwo", BuffAddType = BUFF_REPLACE_EXISTING,
      StacksExclusive = true, BuffType = BUFF_Silence, MaxStack = 1, NumberOfStacks = 1, Duration = 0, DurationVar = "Duration",
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Slow", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetSilenced } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "LuluSkin" } },
  { Function = BBIf, Params = { Src1Var = "LuluSkin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPushCharacterData, Params = { SkinName = "LuluCupcake", TargetVar = "Owner", IDVar = "Model", IDVarTable = "InstanceVars",
        OverrideSpells = false } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "LuluSkin", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPushCharacterData, Params = { SkinName = "LuluKitty", TargetVar = "Owner", IDVar = "Model", IDVarTable = "InstanceVars",
        OverrideSpells = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBPushCharacterData, Params = { SkinName = "LuluSquill", TargetVar = "Owner", IDVar = "Model", IDVarTable = "InstanceVars",
        OverrideSpells = false } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "lulu_w_polymorph_01.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "root", Flags = 0, FOWTeam = TEAM_UNKNOWN,
      SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false,
      UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "Poof" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetSilenced } },
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", DeltaVar = "Slow", DeltaVarTable = "InstanceVars",
      Delta = 0 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetSilenced } },
  { Function = BBPopCharacterData, Params = { TargetVar = "Owner", IDVar = "Model", IDVarTable = "InstanceVars" } },
}
