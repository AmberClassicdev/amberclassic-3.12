-- NOT RETAIL: written for Amberline (150/scripts/README.md). On her while Frozen Tomb is on its way; its caster is the champion aimed at.
-- The missile of the same name shows the ice going over. With the skin Bloodstone Lissandra the effect has its own name, preloaded by the
-- client's stub of this spell (never seen in a replay: it takes the place of the plain one, as with Riot's other skins).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_R_Mark_deadwood.troy", BindObjectVar = "Attacker",
        TargetObjectVar = "Attacker", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_R_Mark.troy", BindObjectVar = "Attacker",
        TargetObjectVar = "Attacker", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Attacker" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Prey", PositionVar = "There" } },
  { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetStatus, Params = { TargetVar = "Prey", DestVar = "CanAim", Status = GetTargetable } },
    { Function = BBIf, Params = { Src1Var = "CanAim", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 4, SpellName = "LissandraR", LevelVar = "Level" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "LissandraREnemy2",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Stun, MaxStack = 1, NumberOfStacks = 1,
          Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true,
          IsHiddenOnClient = false } },
    } },
  } },
  { Function = BBSpawnMinion, Params = { Name = "TestCubeRender10Vision", Skin = "TestCubeRender10Vision", AiScript = "idle.lua",
      PosVar = "There", Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true,
      MagicImmune = true, IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Ice", GoldRedirectTargetVar = "Owner" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ice", AttackerVar = "Owner", BuffName = "ExpirationTimer",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Life", DestVarTable = "NextBuffVars", SrcValue = 2.45 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ice", AttackerVar = "Owner", BuffName = "LissandraR",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
