-- NOT RETAIL: written for Amberline (150/scripts/README.md). Jinx, the Loose Cannon, 3.12.0.258: the buffs she always carries, and Flame
-- Chompers!, which Riot plays in the frame of the cast (six games of 3.12).
CharOnActivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Cycle = 6, CritCycle = 6 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxRamp", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxFresh", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxRocket", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxDrop", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxBoostAt", DestVarTable = "CharVars", SrcValue = -1 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxPassiveMarker",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxTauntCait",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxTauntVi",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
-- The minigun gives nothing before the first rank of Q (wiki, October 2013).
CharOnLevelUpSpellBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Slot", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "JinxQIcon" }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQIcon",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
-- Three chompers, at the point and 175 units to either side of it across the aim, each thrown by a JinxEHit at an invisible unit named k
-- (Riot, 120 casts).
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "JinxE", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
    { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "Moving", Status = IsMoving } },
    { Function = BBIf, Params = { Src1Var = "Moving", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell3_Run", ScaleTime = 0, TargetVar = "Owner", Loop = false,
          Blend = true, Lock = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell3", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
          Lock = false } },
    } },
    { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "From" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBOffsetPosition312, Params = { PosVar = "TargetPos", FromVar = "From", ToVar = "TargetPos", Along = 0, Side = 0,
        ResultVar = "Spot" } },
    { Function = BBSpawnMinion, Params = { Name = "k", Skin = "TestCubeRender10Vision", AiScript = "idle.lua", PosVar = "Spot",
        Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
        IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Cube", GoldRedirectTargetVar = "Owner" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Cube", AttackerVar = "Owner", BuffName = "ExpirationTimer",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Cube", PosVar = "Cube", EndPosVar = "Cube",
        OverrideCastPosition = false, SlotNumber = 4, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
    { Function = BBOffsetPosition312, Params = { PosVar = "TargetPos", FromVar = "From", ToVar = "TargetPos", Along = 0, Side = 175,
        ResultVar = "Spot" } },
    { Function = BBSpawnMinion, Params = { Name = "k", Skin = "TestCubeRender10Vision", AiScript = "idle.lua", PosVar = "Spot",
        Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
        IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Cube", GoldRedirectTargetVar = "Owner" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Cube", AttackerVar = "Owner", BuffName = "ExpirationTimer",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Cube", PosVar = "Cube", EndPosVar = "Cube",
        OverrideCastPosition = false, SlotNumber = 4, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
    { Function = BBOffsetPosition312, Params = { PosVar = "TargetPos", FromVar = "From", ToVar = "TargetPos", Along = 0, Side = -175,
        ResultVar = "Spot" } },
    { Function = BBSpawnMinion, Params = { Name = "k", Skin = "TestCubeRender10Vision", AiScript = "idle.lua", PosVar = "Spot",
        Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
        IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Cube", GoldRedirectTargetVar = "Owner" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Cube", AttackerVar = "Owner", BuffName = "ExpirationTimer",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Cube", PosVar = "Cube", EndPosVar = "Cube",
        OverrideCastPosition = false, SlotNumber = 4, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
-- Mafia Jinx dances to "Get Jinxed": the client's CharScriptJinx and JinxDanceSfx preload the music's effect, and unlike the other sounds
-- of her emotes no animation names it, so the server starts it. No replay shows it (no Mafia Jinx dances in ours).
CharOnEmoteBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxDanceSfx", ResetDuration = 0 } },
  { Function = BBIf, Params = { Src1Var = "EmoteId", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxDanceSfx",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
}
