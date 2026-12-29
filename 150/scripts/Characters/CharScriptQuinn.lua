-- NOT RETAIL: written for Amberline (150/scripts/README.md). Quinn, Demacia's Wings, 3.12.0.258: the buffs she always carries and what Riot
-- sends in the frame of a cast (3.11 and 3.12 replays, 3 games with Quinn).
CharOnActivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GlobalRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnMarkAt", DestVarTable = "CharVars", SrcValue = -10 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnMarkNow", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnUnlock", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnFormAt", DestVarTable = "CharVars", SrcValue = -10 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnFought", DestVarTable = "CharVars", SrcValue = -10 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnHitAt", DestVarTable = "CharVars", SrcValue = -10 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_Respawn.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_GLB_CHANNEL_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Respawn", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false, Riot150Standup = true } },
}
-- Riot plays her Respawn clip at the start and at each resurrection (9 of 9, 3.11 and 3.12).
CharOnResurrectBuildingBlocks = {
  { Function = BBPlayAnimation, Params = { AnimationName = "Respawn", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false, Riot150Standup = true } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_Respawn.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_GLB_CHANNEL_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
-- Riot: in these three casts' own frame Quinn becomes Valor, Valor becomes Quinn, and Heightened Senses shows 1900 around her for 2 s (16
-- casts of the replays). That QuinnWVision goes to the enemy champions within the record's display range is not proven.
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "QuinnR", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnRtimeout",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 20, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "QuinnRFinale", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnRtimeout", ResetDuration = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "QuinnW", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Middle" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_Cas_nova.troy", BindObjectVar = "Nothing", PosVar = "Middle",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRangeDisplayOverride", SpellName = "QuinnW" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Shown", Effect = 5, SpellName = "QuinnW", LevelVar = "Level" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 1900, PosVar = "Middle", Duration = 2,
        SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Reach",
        Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "QuinnWVision",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 0, DurationVar = "Shown", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
          IsHiddenOnClient = true } },
    } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
