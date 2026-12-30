-- Varus, Chain of Corruption: a tendril on its way to a champion near a rooted one (see VarusR.lua and VarusRRoot.lua). NOT RETAIL:
-- written for Amberline (150/scripts/README.md). The player sees VarusRTooltip (VarusRShackles), added with it; the 1.0.0.150 stub
-- preloads Varus_R_secondary_beam, drawn here from the rooted champion to this one, and Varus_R_TendrilTarget on this one.
-- At its 2 s, the champion is struck if it was not yet. The tendril breaks as soon as a pass finds the champion out of reach: 18 of the 104
-- tendrils of the 3.11 to 3.13 replays broke, 0.86 to 2.24 s after they left. The reach is the 600 of the ability page, between the bodies (about
-- 730 between the centres): the last pass before a break was at up to 730 (743 and 779 for two larger champions), the breaks at 703 to 861, and
-- the 82 that rooted ended at up to 682. One taken off early (Leona, 0.55 s, at 472) struck nobody.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Source", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Source", SrcVar = "Source", SrcVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Source", EffectName = "Varus_R_secondary_beam.troy", BoneName = "spine", TargetBoneName = "spine", Flags = 0, EffectIDVar = "Beam", EffectIDVarTable = "InstanceVars",
      TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Varus_R_TendrilTarget.troy", Flags = 0, EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars",
      TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Source", SrcVar = "Source", SrcVarTable = "InstanceVars" } },
  { Function = BBDistanceBetweenObjects, Params = { DestVar = "Distance", ObjectVar1 = "Owner", ObjectVar2 = "Source" } },
  { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 600, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Beam", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Attacker", BuffName = "VarusRImmune" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Expired", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Target", SrcVar = "Owner" } },
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "RLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
              OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Damage", SpellName = "VarusR", Effect = 1, LevelVar = "RLevel" } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Ratio", SpellName = "VarusR", DataField = "Coefficient" } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "VarusRImmune", BuffAddType = BUFF_REPLACE_EXISTING,
            StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0,
            CanMitigateDuration = false, IsHiddenOnClient = true } },
        { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "VarusRHitFlash.troy", Flags = 0, EffectIDVar = "Fx",
            TargetObjectVar = "Target", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
              FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
            DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
            SpellDamageRatioVar = "Ratio", PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "VarusRRoot", BuffAddType = BUFF_REPLACE_EXISTING,
            StacksExclusive = true, BuffType = BUFF_Net, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0,
            CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "VarusWDetonate", BuffAddType = BUFF_REPLACE_EXISTING,
            StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0,
            CanMitigateDuration = false, IsHiddenOnClient = true } },
      } },
    } },
  } },
}
