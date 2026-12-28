-- NOT RETAIL. Sightstone and Ruby Sightstone. Client text of 3.12: "[client text]" Riot's 3.12 replays: the unit VisionWard with the skin SightWard, vision 1100 for 180 seconds. The use takes a charge. "You may
-- have a maximum of 2 wards (3 with the ruby) placed from this item at once": the oldest goes when a further one is placed. The ward
-- refuses the crowd control of its enemies, takes 1 damage from an attack and none from anything else, and hides after 2 seconds (the
-- 1.0.0.132 script). A ward is worth 30 gold; when an Oracle holder within 600 found it for someone else, both get half (client text of
-- Oracle's Elixir: "[client text]"; the half is the wiki's, 2013). Reconstruction:
-- who counts as the finder.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "Ward_Sight_Idle.troy"
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Others", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "ItemID", Value2 = 2045, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Others", SrcValue = 2 } },
  } },
  { Function = BBKeepNewestWards312, Params = { OwnerVar = "Owner", BuffName = "ItemGhostWard", Maximum = 0, MaximumVar = "Others",
      DestVar = "Placed" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBSpawnMinion, Params = { Name = "VisionWard", Skin = "SightWard", AiScript = "idle.lua", PosVar = "TargetPos",
      Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = false, MagicImmune = false,
      IgnoreCollision = false, IsWard = true, Placemarker = false, VisibilitySize = 0, DestVar = "Ward", GoldRedirectTargetVar = "Owner" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ward", AttackerVar = "Ward", BuffName = "SightWardAudioBuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ward", AttackerVar = "Owner", BuffName = "SharedWardBuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 180, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ward", AttackerVar = "Owner", BuffName = "ItemGhostWard",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Invisibility, MaxStack = 1, NumberOfStacks = 1,
      Duration = 180, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBGetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", DestVar = "Charges" } },
  { Function = BBMath, Params = { Src1Var = "Charges", Src1Value = 0, Src2Value = 1, DestVar = "Charges", MathOp = MO_SUBTRACT } },
  { Function = BBSetItemCharges312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Charges = 0,
      ChargesVar = "Charges" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Ward", AttackerVar = "Owner", BuffName = "ItemPlacementMissile",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBIf, Params = { Src1Var = "Scout", Src1VarTable = "AvatarVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Ward", AttackerVar = "Owner", BuffName = "MasteryScoutBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 180, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "ItemPlacementMissile", TargetVar = "Owner" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 1100, TargetVar = "Owner", Duration = 180,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Bubble",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetForceRenderParticles } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "LifeTime", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SightWardStealth",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Invisibility, MaxStack = 1, NumberOfStacks = 1,
        Duration = 600, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastDrain", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = -1, PARType = PAR_SHIELD } },
  } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "ScriptName", Value2 = "GlobalWallPush", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Net, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Silence, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Blind, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Suppression, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_CombatDehancer, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
  } },
}
BuffOnHealBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = 0 } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS_NOT, Value1 = DAMAGESOURCE_ATTACK }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 1 } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bubble", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 600,
        DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}
BuffOnDeathBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Finder", SrcVar = "Nothing" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 600,
          Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Unit", BuffName = "OracleElixirSight" }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Finder", SrcVar = "Unit" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
          } },
        } },
      } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 600,
          Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Unit", BuffName = "OracleExtractSight" }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Finder", SrcVar = "Unit" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
          } },
        } },
      } },
      { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Finder", Src2Var = "Attacker", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBIncGold, Params = { TargetVar = "Attacker", Delta = 15.0 } },
          { Function = BBIncGold, Params = { TargetVar = "Finder", Delta = 15.0 } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBIncGold, Params = { TargetVar = "Attacker", Delta = 30 } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBIncGold, Params = { TargetVar = "Attacker", Delta = 30 } },
      } },
    } },
  } },
}
