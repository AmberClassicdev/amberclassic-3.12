-- NOT RETAIL: written for Amberline (150/scripts/README.md). Damnation: 0.75 armor and ability power per soul (wiki, October 2013); he
-- gains no armor from levels (his record). He picks up a soul within 330 of him, his lantern within 400 of it (RiotZed, 4.17 replays), and
-- the soul flies to him as ThreshPassiveSoulsVlad. The same buff picks the clip and spell of his next attack by distance (short up to 300,
-- middle up to 450, long beyond: Riot, 492 attacks, whose bands overlap a little) and shows how far Flay's passive has built up:
-- ThreshQPassive1 to 4 at about 0.5, 4.5, 7 and 9.5 s after an attack (Riot, checked there once a second).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Next", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 4, CancelAttack = false,
      AutoAttackSpellLevel = 1 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "ThreshSouls", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0.75, DestVar = "Gain",
      MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 330,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Soul", BuffNameFilter = "ThreshPassiveSoulsDead",
        InclusiveBuffFilter = true }, SubBlocks = {
      -- The soul leaves 50 above the ground in its first second, 100 above after it (3.11 and 3.12 replays: 403 and 766; age 1.0 at most in 98 percent of the
      -- first, more than 1.0 in 90 percent of the second), and 100 to the lantern (154 of 154).
      { Function = BBSetVarInTable, Params = { DestVar = "SoulHeight", SrcValue = 100 } },
      { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Soul", BuffName = "ThreshPassiveSoulsDead", DestVar = "Left" } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 14, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "SoulHeight", SrcValue = 50 } },
      } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Soul", AttackerVar = "Owner", BuffName = "ThreshPassiveSoulsDead",
          ResetDuration = 0 } },
      { Function = BBMath, Params = { Src1Var = "ThreshSouls", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
          DestVar = "ThreshSouls", DestVarTable = "CharVars", MathOp = MO_ADD } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Soul", PositionVar = "SoulPos" } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
          OverrideCastPosition = true, OverrideCastPosVar = "SoulPos", CastHeight312 = 0, CastHeight312Var = "SoulHeight", SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 1,
          OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
          UpdateAutoAttackTimer = false } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Lantern_Open", ScaleTime = 0, TargetVar = "Owner", Loop = false,
          Blend = false, Lock = false } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshPassiveSoulsGain",
          BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 9999, NumberOfStacks = 1,
          Duration = 9999, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Soul_Eat_buf.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 2500,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Lantern", BuffNameFilter = "ThreshLanternVisualBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Lantern", Range = 400,
          Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Soul", BuffNameFilter = "ThreshPassiveSoulsDead",
          InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBSpellBuffRemove, Params = { TargetVar = "Soul", AttackerVar = "Owner", BuffName = "ThreshPassiveSoulsDead",
            ResetDuration = 0 } },
        { Function = BBMath, Params = { Src1Var = "ThreshSouls", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
            DestVar = "ThreshSouls", DestVarTable = "CharVars", MathOp = MO_ADD } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Soul", PositionVar = "SoulPos" } },
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
        { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Lantern", PosVar = "Lantern", EndPosVar = "Lantern",
            OverrideCastPosition = true, OverrideCastPosVar = "SoulPos", CastHeight312 = 100, SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 1,
            OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
            UpdateAutoAttackTimer = false } },
        { Function = BBPlayAnimation, Params = { AnimationName = "Lantern_Open", ScaleTime = 0, TargetVar = "Owner", Loop = false,
            Blend = false, Lock = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshPassiveSoulsGain",
            BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 9999, NumberOfStacks = 1,
            Duration = 9999, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Soul_Eat_buf.troy", BindObjectVar = "Lantern",
            TargetObjectVar = "Lantern", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "Next", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 1.03, DestVar = "Next", DestVarTable = "InstanceVars",
        MathOp = MO_ADD } },
    { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 0 } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "ThreshAttackAt", Src2VarTable = "CharVars",
            Src2Value = 0, DestVar = "Rest", MathOp = MO_SUBTRACT } },
        { Function = BBIf, Params = { Src1Var = "Rest", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 1 } },
        } },
        { Function = BBIf, Params = { Src1Var = "Rest", Value2 = 4, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 2 } },
        } },
        { Function = BBIf, Params = { Src1Var = "Rest", Value2 = 6.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 3 } },
        } },
        { Function = BBIf, Params = { Src1Var = "Rest", Value2 = 9.3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 4 } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Want", Src2Var = "ThreshStage", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "ThreshStage", DestVarTable = "CharVars", SrcVar = "Want" } },
      { Function = BBIf, Params = { Src1Var = "Want", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive1",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2500, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Want", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive2",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2500, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Want", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive3",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2500, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Want", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive4",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2500, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 3, SpellName = "ThreshE", LevelVar = "ELevel" } },
      { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
      { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Most",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Value = 0.01, DestVar = "Most", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Var = "ThreshSouls", Src2VarTable = "CharVars", Src2Value = 0,
          DestVar = "Most", MathOp = MO_ADD } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ThreshSouls", ValueVarTable = "CharVars", Index = 1,
          SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Most", Index = 2, SlotNumber = 2, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "ThreshStage", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive1" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive1",
          ResetDuration = 0 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "ThreshStage", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive2" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive2",
          ResetDuration = 0 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "ThreshStage", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive3" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive3",
          ResetDuration = 0 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "ThreshStage", Src1VarTable = "CharVars", Value2 = 4, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive4" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQPassive4",
          ResetDuration = 0 } },
    } },
  } },
}
BuffOnPreAttackBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "FromHere", DestVar = "Distance" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Reach", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 300, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Reach", SrcValue = 2 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 450, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Reach", SrcValue = 3 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Reach", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
        SpellName = "ThreshBasicAttack1S", TargetVar = "Owner" } },
  } },
  { Function = BBIf, Params = { Src1Var = "Reach", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
        SpellName = "ThreshBasicAttack1M", TargetVar = "Owner" } },
  } },
  { Function = BBIf, Params = { Src1Var = "Reach", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
        SpellName = "ThreshBasicAttack1L", TargetVar = "Owner" } },
  } },
}
