-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Mark's second cast: Zed and its shadow trade places. The buff of the
-- same name is the time he has for it.
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedRShadowBuff",
      InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Mine", SrcVar = "Shadow" } },
  } },
  { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "ZedPos" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Mine", PositionVar = "ShadowPos" } },
    { Function = BBTeleportToPosition, Params = { OwnerVar = "Owner", CastPositionName = "ShadowPos" } },
    { Function = BBTeleportToPosition, Params = { OwnerVar = "Mine", CastPositionName = "ZedPos" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneSwap.troy", BindObjectVar = "Nothing",
          PosVar = "ZedPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ZedPos",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneSwap.troy", BindObjectVar = "Nothing",
          PosVar = "ShadowPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedR2", ResetDuration = 0 } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetSpell, Params = { SlotNumber = 3, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ZedUlt",
      TargetVar = "Owner" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "ZedRReady", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
      DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 3, Src = 0, SrcVar = "Left", BroadcastEvent = false, ReadyVoice312 = false } },
}
