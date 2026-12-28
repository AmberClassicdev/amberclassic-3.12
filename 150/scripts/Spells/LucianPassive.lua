-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lightslinger: 0.2 s after the launch of the attack made with LucianPassiveBuff
-- (Riot, 171 shots: 0.19 to 0.25 s, before or after the first shot lands) he fires LucianPassiveShot at the unit he is attacking then; if
-- it is gone, at the nearest one, and if there is none LucianPassiveShotDummy flies to where the first one stood (Riot, 18 times). That the
-- nearest one is looked for within 650 is not proven. Lucian_P_sound_only is drawn 4.5 s after the last arming if he still holds it (Riot:
-- 47 of the 67 creates come 4.45 to 4.96 s after a cast or the end of the buff; the other 20 were not explained). The numbers of his
-- tooltips are kept here too: half of his attack damage and all of it on this buff, both rounded down (Riot). His attacks take the clips
-- _Fast from 1.3 attacks per second (Riot, 3.12: always with 2.06 times his base speed, 1.31, and never below 2.02, 1.29, but for the first
-- moments; the exact number is not known).
PersistsThroughDeath = true
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetAttacksPerSecond312, Params = { TargetVar = "Owner", DestVar = "Pace" } },
  { Function = BBIf, Params = { Src1Var = "Pace", Value2 = 1.3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "LucianQuick", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LucianQuick", DestVarTable = "CharVars", SrcValue = 1 } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Attack1_Fast", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "Attack2_Fast", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit", OverrideAnim = "Crit1_Fast", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit2", OverrideAnim = "Crit2_Fast", OwnerVar = "Owner" } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "LucianQuick", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LucianQuick", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit2", OwnerVar = "Owner" } },
    } },
  } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "LucianSoundAt", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "LucianSoundAt", Src2VarTable = "CharVars",
        CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LucianSoundAt", DestVarTable = "CharVars", SrcValue = -1 } },
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassiveBuff" }, SubBlocks = {
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_P_sound_only.troy", BindObjectVar = "Owner",
            TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "LucianShotAt", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "LucianShotAt", Src2VarTable = "CharVars",
        CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LucianShotAt", DestVarTable = "CharVars", SrcValue = -1 } },
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "LucianShotOn", SrcVarTable = "CharVars" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
        { Function = BBGetAttackTarget, Params = { UnitVar = "Owner", DestVar = "Held" } },
        { Function = BBIf, Params = { Src1Var = "Held", Src2Var = "Nothing", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Held", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Held", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
              { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
              { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Held", PointVar = "FromHere", DestVar = "Gap" } },
              { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 950, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Held" } },
              } },
            } },
          } },
        } },
        { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
        } },
        { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 650,
              Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1,
              InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Unit" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
          } },
        } },
        { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Prey", PosVar = "Prey", EndPosVar = "Prey",
              OverrideCastPosition = false, SlotNumber = 6, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
              FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "LucianShotTo",
              PosVarTable = "CharVars", EndPosVar = "LucianShotTo", EndPosVarTable = "CharVars", OverrideCastPosition = false,
              SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true,
              UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
        } },
      } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "Tips", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "Full" } },
    { Function = BBMath, Params = { Src1Var = "Full", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Half", Src1Value = 0, Src2Value = 1, DestVar = "Half", MathOp = MO_ROUNDDOWN } },
    { Function = BBMath, Params = { Src1Var = "Full", Src1Value = 0, Src2Value = 1, DestVar = "Full", MathOp = MO_ROUNDDOWN } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Half" } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 2, ValueVar = "Full" } },
    { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Q", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "Q", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Part", Effect = 2, SpellName = "LucianQ", LevelVar = "Q" } },
      { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0.01, DestVar = "Part", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Part",
          MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Part", Index = 1, SlotNumber = 0, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "WPart", Coefficient = 2, SpellName = "LucianW" } },
    { Function = BBMath, Params = { Src1Var = "WPart", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "WPart",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "WPart", Index = 1, SlotNumber = 1, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "R", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "R", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetAttacksPerSecond312, Params = { TargetVar = "Owner", DestVar = "Rate" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Fast", Effect = 3, SpellName = "LucianR", LevelVar = "R" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Slow", Effect = 4, SpellName = "LucianR", LevelVar = "R" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 1, SpellName = "LucianR", LevelVar = "R" } },
      { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Fast", Src2Value = 0, DestVar = "Rate",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Slow", Src2Value = 0, DestVar = "Rate", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Rate", Src1Value = 0, Src2Var = "Time", Src2Value = 0, DestVar = "Shots",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Shots", Src1Value = 0, Src2Value = 1, DestVar = "Shots", MathOp = MO_ROUNDDOWN } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Hurt", Effect = 2, SpellName = "LucianR", LevelVar = "R" } },
      { Function = BBGetSpellCoefficient, Params = { DestVar = "APPart", Coefficient = 1, SpellName = "LucianR" } },
      { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "AP" } },
      { Function = BBMath, Params = { Src1Var = "AP", Src1Value = 0, Src2Var = "APPart", Src2Value = 0, DestVar = "AP",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Var = "AP", Src2Value = 0, DestVar = "Hurt", MathOp = MO_ADD } },
      { Function = BBGetSpellCoefficient, Params = { DestVar = "ADPart", Coefficient = 2, SpellName = "LucianR" } },
      { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Var = "ADPart", Src2Value = 0, DestVar = "Bonus",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Hurt", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Var = "Shots", Src2Value = 0, DestVar = "Total",
          MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Total", Index = 1, SlotNumber = 3, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Shots", Index = 2, SlotNumber = 3, SlotType = SpellSlots,
          SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}
-- The second shot: half damage on champions and turrets, all of it on minions and monsters (wiki, October 2013; the 3.12 replays: 0.5 on
-- champions, 1 on minions). Turrets: RiotZed, 4.17 replays.
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "LucianHalf", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "LucianHalf", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Weak", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Weak", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Weak", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Weak", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.5, DestVar = "DamageAmount",
          MathOp = MO_MULTIPLY } },
    } },
  } },
}
