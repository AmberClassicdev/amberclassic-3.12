-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zed, the Master of Shadows, 3.12.0.258: passive Contempt for the Weak and the
-- buffs he always carries. The bonus is 6, 8 or 10 percent of the target's maximum health, from levels 1, 7 and 17, on a target below 50
-- percent health, once per 10 seconds and per target, not on structures (wiki, Zed, October 2013; the client's tooltip has only @f1@). Riot
-- = the 3.11 and 3.12 replays (11 games with Zed). The buffs, zed_passive_proc_tar and ZedPassiveCD (10 s) are Riot's.
CharOnActivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "IsNinja",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedMarker",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedPassiveToolTip",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedRunSpeed",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedEmoteReady", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
CharOnLevelUpSpellBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Slot", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ZedWPassiveBuff" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedWPassiveBuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
}
CharOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "ZedPassiveCD" }, SubBlocks = {
          { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth,
              PARType = PAR_MANA } },
          { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
          { Function = BBIf, Params = { Src1Var = "Health", Src2Var = "Half", CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "HeroLevel" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 0.06 } },
            { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 7, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 0.08 } },
            } },
            { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 17, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 0.1 } },
            } },
            { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Bonus",
                MathOp = MO_MULTIPLY } },
            { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
            { Function = BBSpellEffectCreate, Params = { EffectName = "zed_passive_proc_tar.troy", BindObjectVar = "Target",
                TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ZedPassiveCD",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                Damage = 0, DamageVar = "Bonus", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
          } },
        } },
      } },
    } },
  } },
}
-- Riot: his shadows turn and play their throw in the cast's own frame.
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "ZedShuriken", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedWShadowBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBFaceDirection, Params = { TargetVar = "Shadow", LocationVar = "TargetPos" } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Shadow", Loop = false, Blend = false,
          Lock = false } },
    } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedRShadowBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBFaceDirection, Params = { TargetVar = "Shadow", LocationVar = "TargetPos" } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Shadow", Loop = false, Blend = false,
          Lock = false } },
    } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
-- Riot, 3.12 replays: a shadow stands on Zed, faces him and answers when he dances, taunts or jokes (9 times), not when he laughs (14).
-- None within 3 s of the last one (3.003 s is enough), and none while a shadow of his spells stands (seen once).
CharOnEmoteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "EmoteId", Value2 = 2, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Free", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "ZedEmoteReady", Src2VarTable = "CharVars",
        CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Free", SrcValue = 1 } },
    } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedWShadowBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Free", SrcValue = 0 } },
    } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedRShadowBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Free", SrcValue = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Free", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 3, DestVar = "ZedEmoteReady", DestVarTable = "CharVars",
          MathOp = MO_ADD } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedEmoteBuff", ResetDuration = 0 } },
      { Function = BBSetVarInTable, Params = { DestVar = "EmoteId", DestVarTable = "NextBuffVars", SrcVar = "EmoteId" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedEmoteBuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
}
