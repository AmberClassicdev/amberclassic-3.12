-- NOT RETAIL: written for Amberline (150/scripts/README.md). Judgment (E), 3.12.0.258: for Effect2 s, each second Effect1 + Effect3 percent
-- of his total attack damage to the enemies within CastRangeDisplayOverride, Effect4 percent of it to minions and monsters. Riot deals half
-- a second's worth at his first update after the cast and every 0.5 s (0.52 measured) after it, six times, the sixth ending the spin; Riot
-- = the 3.11 replays (4 games with Garen, before his 3.12 visual update: same numbers, other names). The 3.15 notes mend a first strike
-- that "did not damage units"; the 3.11 replays show it dealing damage like the others (120 of 131 spins with a hit), so it does here. A
-- critical strike adds half of the critical bonus to the attack damage part (wiki, October 2013: 105 percent for 70). He walks through
-- units, 20 percent slower while a minion or monster stands within 100 of him (the distance is a choice). He cannot attack. After 1 s
-- (Riot; the wiki says 0.5) the slot is GarenECancel. The cooldown starts with the end.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 2, SpellName = "GarenE", LevelVar = "Level" } },
  { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "GarenECancel",
      TargetVar = "Owner" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 2, Src = 1, BroadcastEvent = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Strikes", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Through", DestVarTable = "InstanceVars", SrcValue = false } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBStopCurrentOverrideAnimation, Params = { AnimationName = "Run", TargetVar = "Owner", Blend = true } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_e_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_e_spin.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_aa_sword_swipe_front.troy", BindObjectVar = "Owner",
      BoneName = "Weapon", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBIf, Params = { Src1Var = "Through", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = -0.2 } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Through", DestVarTable = "InstanceVars", SrcValue = false } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 100,
      Flags = "AffectEnemies AffectNeutral AffectMinions ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Through", DestVarTable = "InstanceVars", SrcValue = true } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastStrike",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Strikes", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Strikes",
        DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell3", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = false,
        Lock = false } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Flat", Effect = 1, SpellName = "GarenE", LevelVar = "Level" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 3, SpellName = "GarenE", LevelVar = "Level" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Lesser", Effect = 4, SpellName = "GarenE", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Lesser", Src1Value = 0, Src2Value = 0.01, DestVar = "Lesser", MathOp = MO_MULTIPLY } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Part",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0.01, DestVar = "Part", MathOp = MO_MULTIPLY } },
    { Function = BBGetStat, Params = { Stat = GetFlatCritDamageMod, TargetVar = "Owner", DestVar = "CritBonus" } },
    { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Value = 1, DestVar = "CritBonus", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Value = 0.5, DestVar = "CritBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Value = 1, DestVar = "CritPart", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "CritPart", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "CritPart",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Flat", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Normal", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Normal", Src1Value = 0, Src2Value = 0.5, DestVar = "Normal", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Flat", Src1Value = 0, Src2Var = "CritPart", Src2Value = 0, DestVar = "Critical",
        MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Critical", Src1Value = 0, Src2Value = 0.5, DestVar = "Critical", MathOp = MO_MULTIPLY } },
    { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Owner", DestVar = "CritChance" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Radius", DataField = "CastRangeDisplayOverride", SpellName = "GarenE" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Radius",
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Hit", SrcValue = true } },
      { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
        { Function = BBCanSeeTarget, Params = { ViewerVar = "Owner", TargetVar = "Unit", ResultVar = "Hit" } },
      } },
      { Function = BBIf, Params = { Src1Var = "Hit", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcVar = "Normal" } },
        { Function = BBIf, Params = { Src1Var = "CritChance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcVar = "Critical" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "Amount", Src1Value = 0, Src2Var = "Lesser", Src2Value = 0, DestVar = "Amount",
              MathOp = MO_MULTIPLY } },
        } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
            DamageVar = "Amount", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_e_tar.troy", BindObjectVar = "Unit",
              BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
              FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_e_tar.troy", BindObjectVar = "Unit",
              BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
              FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Strikes", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBStopCurrentOverrideAnimation, Params = { AnimationName = "Spell3", TargetVar = "Owner", Blend = true } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "GarenQHaste" }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_SPELL1", OwnerVar = "Owner" } },
  } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_e_cancel.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "GarenE",
      TargetVar = "Owner" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Wait", DataField = "Cooldown", SpellName = "GarenE", DataFieldByLevel = true,
      LevelVar = "Level" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Wait",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 2, Src = 0, SrcVar = "Wait", BroadcastEvent = false } },
}
