-- NOT RETAIL: written for Amberline (150/scripts/README.md). Karma, the Enlightened One, 3.12.0.258, with the abilities of her 3.5
-- relaunch. Riot = one 3.12 replay and two 3.11 replays with Karma. Mantra has its first rank from the start (Riot: her second one comes at
-- level 6). Gathering Fire: a basic attack that lands on a champion takes 1 s off Mantra's cooldown, each ability damage on one 2 s; every
-- one of the 211 Riot sent has its effect. The disk on her back spins while Mantra is ready and winds down when it is used; Riot's server
-- looks every half second (clips 0 to 0.5 s after Mantra and after its cooldown). Tooltips: Mantra's own numbers at its rank. The flame of
-- Soulflare is kept here, since Riot sent no unit and no buff for it: a quarter of a second between two renewals of the slow, and the
-- eruption after 1.5 s.
CharOnActivateBuildingBlocks = {
  { Function = BBIncSpellLevel, Params = { SpellSlotOwnerVar = "Owner", SpellSlot = 3, SlotType = SpellSlots } },
  { Function = BBSetVarInTable, Params = { DestVar = "Flame", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Spinning", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KarmaPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBPlayAnimation, Params = { AnimationName = "DiskSpin", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false,
      Lock = false } },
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
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLeft", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBMath, Params = { Src1Var = "MantraLeft", Src1Value = 0, Src2Value = 1, DestVar = "MantraLeft", MathOp = MO_SUBTRACT } },
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, SlotNumber = 3, Src = 0, SrcVar = "MantraLeft", BroadcastEvent = false } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "karma_passive_refresh.troy", BindObjectVar = "Owner",
          BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Value", Effect = 1, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Value", Index = 1, SlotNumber = 0, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Value", Effect = 2, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Value", Index = 2, SlotNumber = 0, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Value", Effect = 3, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Value", Index = 1, SlotNumber = 1, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Value", Effect = 4, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Value", Index = 1, SlotNumber = 2, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastDisk",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLeft", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBSetVarInTable, Params = { DestVar = "Ready", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "MantraLeft", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "KarmaMantra" }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Ready", SrcValue = 1 } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Ready", Src2Var = "Spinning", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Spinning", DestVarTable = "CharVars", SrcVar = "Ready" } },
      { Function = BBIf, Params = { Src1Var = "Ready", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBPlayAnimation, Params = { AnimationName = "DiskSpin", ScaleTime = 0, TargetVar = "Owner", Loop = false,
            Blend = false, Lock = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBPlayAnimation, Params = { AnimationName = "DiskSpinOnce", ScaleTime = 0.25, TargetVar = "Owner", Loop = false,
            Blend = false, Lock = false } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Flame", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "FlameEnd", Src2VarTable = "CharVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Flame", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_MQexplosion_nova_02.troy", BindObjectVar = "Nothing",
          PosVar = "FlamePoint", PosVarTable = "CharVars", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
      { Function = BBSetVarInTable, Params = { DestVar = "Damage", SrcValue = 0 } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Extra", Effect = 2, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
      { Function = BBGetSpellCoefficient, Params = { DestVar = "ExtraRatio", Coefficient = 1, SpellName = "KarmaQ" } },
      { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Power" } },
      { Function = BBMath, Params = { Src1Var = "Power", Src1Value = 0, Src2Var = "ExtraRatio", Src2Value = 0, DestVar = "Bonus",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Extra",
          MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "Damage",
          MathOp = MO_ADD } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "FlamePoint", CenterVarTable = "CharVars",
          Range = 250, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
        { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Unit", BuffName = "KarmaQMissileMantraSlow", DestVar = "Left" } },
        { Function = BBIf, Params = { Src1Var = "Left", Value2 = 1.5, CompareOp = CO_LESS_THAN }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.5 } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "KarmaQMissileMantraSlow",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
              Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
        } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
            DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLeft", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
              SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
          { Function = BBMath, Params = { Src1Var = "MantraLeft", Src1Value = 0, Src2Value = 2, DestVar = "MantraLeft",
              MathOp = MO_SUBTRACT } },
          { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
              SlotType = SpellSlots, SlotNumber = 3, Src = 0, SrcVar = "MantraLeft", BroadcastEvent = false } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "karma_passive_refresh.troy", BindObjectVar = "Owner",
              BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
      } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastFlame",
          TrackTimeVarTable = "CharVars", ExecuteImmediately = false }, SubBlocks = {
        { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "FlamePoint", CenterVarTable = "CharVars",
            Range = 250, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit",
            InclusiveBuffFilter = true }, SubBlocks = {
          { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Unit", BuffName = "KarmaQMissileMantraSlow", DestVar = "Left" } },
          { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0.3, CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.5 } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "KarmaQMissileMantraSlow",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
                Duration = 0.3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
