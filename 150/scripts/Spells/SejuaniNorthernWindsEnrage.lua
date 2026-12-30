-- NOT RETAIL: written for Amberline (150/scripts/README.md). Flail of the Northern Winds, armed for 2.5 s (Riot; three replays). Her next
-- basic attack is SejuaniBasicAttackW, at once if she was attacking, and hits the target and the units within 300 of it (the record's
-- CastRadius; the replays agree with 300 but do not prove it). By that hit, by casting the spell again (free, after 0.75 s) or by time, the
-- swings start and with them the cooldown (Riot).
-- 3.11 and 3.12 replays: 50 more attack range while the attack is armed, 25 during the flail that follows.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 50 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_w_buf.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_w_buf_02.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_GLB_WEAPON_1", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false, SendsCaster = true } },
  { Function = BBCancelAutoAttack, Params = { TargetVar = "Owner", Reset = true } },
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 4, CancelAttack = true,
      AutoAttackSpellLevel = 1 } },
  { Function = BBSetPARCostInc, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 1, SlotType = SpellSlots, Cost = -100,
      PARType = PAR_MANA } },
  { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "SejuaniNorthernWindsRemoval", TargetVar = "Owner" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 1, Src = 0.75, BroadcastEvent = false } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 300,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "FrostArmorEnd", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
          DestVar = "Left", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 2, DestVar = "Left", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 6, DestVar = "Left", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "FrostArmorEnd",
          DestVarTable = "CharVars", MathOp = MO_ADD } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveStacks",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
          IsHiddenOnClient = false } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
          ResetDuration = 0 } },
      { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
            IsHiddenOnClient = true } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Side" } },
        { Function = BBIf, Params = { Src1Var = "Side", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostChaos",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrost",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
      } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniNorthernWindsEnrageDamage",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
          Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = true } },
  { Function = BBSetSpell, Params = { SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "SejuaniNorthernWinds", TargetVar = "Owner" } },
  { Function = BBSetPARCostInc, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 1, SlotType = SpellSlots, Cost = 0, PARType = PAR_MANA } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Wait", DataField = "Cooldown", SpellName = "SejuaniNorthernWinds",
      DataFieldByLevel = true, LevelVar = "Level" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Wait",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 1, Src = 0, SrcVar = "Wait", BroadcastEvent = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniNorthernWinds",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 4.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
