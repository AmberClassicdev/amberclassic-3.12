-- NOT RETAIL: written for Amberline (150/scripts/README.md). The claw: Effect1 (+ Coefficient x ability power) of LissandraE to each enemy
-- it passes; LissandraEDamage, 1.5 s, marks them (Riot). With the skin Bloodstone Lissandra the effect has its own name, preloaded by the
-- client's stub of this spell (never seen in a replay: it takes the place of the plain one, as with Riot's other skins).
TargetExecuteBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "LissandraEDamage" }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "LissandraEDamage",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "LissandraE", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "LissandraE" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_Deadwood_E_tar.troy", BindObjectVar = "Target",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_E_tar.troy", BindObjectVar = "Target",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
SpellOnMissileEndBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LissandraClawEnd", DestVarTable = "CharVars", SrcVar = "MissileEndPosition" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "LissandraClawOver", SecondsVarTable = "CharVars" } },
}
