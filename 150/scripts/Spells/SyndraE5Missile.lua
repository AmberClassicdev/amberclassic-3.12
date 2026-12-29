-- Syndra, Scatter the Weak: a line of the wave at rank 5 (Syndra_E5_Missile) (see SyndraE.lua). NOT RETAIL: written for Amberline (150/scripts/README.md).
-- The first ray to reach an enemy strikes it, once a cast (SyndraEStruck, not sent): Syndra_E_hit, the damage, a knockback at 1600/s straight away from
-- Syndra, and SyndraEMissile with SyndraEDebuff until the push ends, no longer than 0.5 s. Riot's 3.11 server, two games with a Syndra: both are
-- Knockback (47 of 60 on an enemy) and nothing stuns the unit; a champion goes 228 to 264 (10 of 14; 240 here), a minion about 338.
-- The line also meets her Dark Spheres, which nothing can target (SyndraQSpell on them), but not the one Force of Will holds.
LineMissileMeetsBuff150 = "SyndraQSpell"
LineMissileSkipsBuff150 = "SyndraWHeld"
TargetExecuteBuildingBlocks = {
  -- A Dark Sphere of hers. Riot (6 replays, 1.0.0.1501 to 154, 168 pushes): the first line to reach it pushes it, once a cast, with SyndraEMissile
  -- and SyndraEDebuff on it until the push ends. It leaves the point the wave was cast from (not where Syndra stands by then), 836 further
  -- than it lay and at most 1190 from that point, at 2000/s, a wall before that.
  { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraQSpell" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Attacker", BuffName = "SyndraEImmunity" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEImmunity",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEMissile",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEDebuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSetVarInTable, Params = { DestVar = "PushFrom", SrcVar = "SyndraEOrigin", SrcVarTable = "CharVars" } },
      { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Lay", ObjectVar = "Target", PointVar = "PushFrom" } },
      { Function = BBMath, Params = { Src1Var = "Lay", Src1Value = 0, Src2Value = 836, DestVar = "PushReach", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "PushReach", Src1Value = 0, Src2Value = 1190, DestVar = "PushReach", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "PushReach", Src2Var = "Lay", Src1Value = 0, Src2Value = 0, DestVar = "PushTime", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "PushTime", Src1Value = 0, Src2Value = 2000, DestVar = "PushTime", MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "PushTime", Src1Value = 0, Src2Value = 0.1, DestVar = "PushTime", MathOp = MO_ADD } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "PushLevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
          OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
      { Function = BBSetVarInTable, Params = { DestVar = "PushFrom", DestVarTable = "NextBuffVars", SrcVar = "PushFrom" } },
      { Function = BBSetVarInTable, Params = { DestVar = "PushReach", DestVarTable = "NextBuffVars", SrcVar = "PushReach" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "PushLevel" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEFlight",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 0,
          DurationVar = "PushTime", BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
  -- The 1.0.0.150 record of the line names AffectFriends and the lines start on Syndra: only an enemy is struck (owner, 20 December 2026:
  -- "Syndra can push herself with her E"; the ability is described as hitting enemies).
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Target", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Attacker", BuffName = "SyndraEStruck" }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
          OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Damage", SpellName = "SyndraE", Effect = 1, LevelVar = "ELevel" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Ratio", SpellName = "SyndraE", DataField = "Coefficient" } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", PosVar = "Target", EffectName = "Syndra_E_hit.troy", Flags = 0, EffectIDVar = "HitFx",
            TargetObjectVar = "Target", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
            FacesTarget = false } },
      -- A unit a pushed sphere already struck (SyndraEMarker, SyndraEFlight.lua) takes no second damage (choice).
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Attacker", BuffName = "SyndraEMarker" }, SubBlocks = {
        { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
            DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0,
            SpellDamageRatioVar = "Ratio", PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEStruck",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEMissile",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEDebuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "From" } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "At" } },
        { Function = BBDistanceBetweenPoints, Params = { DestVar = "Knock", Point1Var = "From", Point2Var = "At" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Push", SrcValue = 338 } },
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Push", SrcValue = 240 } },
        } },
        { Function = BBMath, Params = { Src1Var = "Knock", Src1Value = 0, Src2Var = "Push", Src2Value = 0, DestVar = "Knock", MathOp = MO_ADD } },
        { Function = BBGetOffsetAngle, Params = { UnitVar = "Attacker", OffsetPointVar = "Target", OutputAngleVar = "Angle" } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Attacker", Distance = 0, DistanceVar = "Knock", OffsetAngle = 0,
            OffsetAngleVar = "Angle", PositionVar = "Destination" } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Attacker", BuffName = "SyndraEMissile" }, SubBlocks = {
          { Function = BBMove, Params = { UnitVar = "Target", TargetVar = "Destination", Speed = 1600, Gravity = 0, MoveBackBy = 0,
              MovementType = FIRST_COLLISION_HIT, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0 } },
        } },
        { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Target", SourceVar = "Attacker" } },
      } },
    } },
  } },
}
