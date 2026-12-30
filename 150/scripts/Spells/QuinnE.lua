-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault (E), 3.12.0.258. She flies to the unit at 1700 + 89000 / distance (fits
-- Riot's 12 speeds within 1 percent, 1825 to 2116), 50 short of it: Effect2 (+ Coefficient x bonus attack damage), a push of 0.3 s (26 to
-- 148 long on 12 vaults, by a rule that is not known, 75 here), Effect1 percent of slow that fades over Effect3 s; then she leaps back to
-- 575 from where the unit was pushed to (Riot: 565 to 576 on seven of nine vaults) in 0.37 s. When she reaches the unit within 0.1 s, the
-- leap goes 175 further at the same speed: 750 from it (3.11 to 3.13 replays: all 13 vaults that short, none of the 82 longer ones). Harrier marks the unit at Valor's next update
-- after the cast. The push needs the stun (QuinnEBump): a unit that refuses it is not moved, as on Riot's server the Dragon and Olaf in Ragnarok
-- take Hecarim's charge without its stun and without its knockback. The same test stands before every push written outside its own buff.
TargetExecuteBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", DestVarTable = "NextBuffVars", SrcVar = "Target" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Valor", DestVarTable = "NextBuffVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnVaulted", DestVarTable = "CharVars", SrcVar = "Target" } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnMarkNow", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell3_dash", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "FromHere", DestVar = "Gap" } },
  { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 50, DestVar = "Gap", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Value = 89000, Src2Var = "Gap", Src2Value = 0, DestVar = "Speed", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1Value = 0, Src2Value = 1700, DestVar = "Speed", MathOp = MO_ADD } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBMoveToUnit, Params = { UnitVar = "Owner", TargetVar = "Target", Speed = 0, SpeedVar = "Speed", Gravity = 0,
      MoveBackBy = 50, MaxTrackDistance = 1200, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Prey", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Valor", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnMoveSuccessBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Prey", SrcVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_E_tar.troy", BindObjectVar = "Prey", TargetObjectVar = "Prey",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Prey" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "QuinnEBump",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Stun, MaxStack = 1, NumberOfStacks = 1, Duration = 0.3,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "QuinnERoot",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
  { Function = BBGetOffsetAngle, Params = { UnitVar = "Prey", OffsetPointVar = "Here", OutputAngleVar = "Back" } },
  { Function = BBIf, Params = { Src1Var = "Valor", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Prey", Distance = 500, OffsetAngle = 0, OffsetAngleVar = "Back",
        PositionVar = "Middle" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Prey", PointVar = "FromHere", DestVar = "Gap" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Middle", DestVar = "Leap" } },
    { Function = BBMath, Params = { Src1Var = "Leap", Src1Value = 0, Src2Value = 0.37, DestVar = "Speed", MathOp = MO_DIVIDE } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Flown", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "Flown", Value2 = 0.11, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Prey", Distance = 675, OffsetAngle = 0, OffsetAngleVar = "Back",
          PositionVar = "Middle" } },
    } },
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell3_flip", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = true } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_E_end.troy", BindObjectVar = "Nothing", PosVar = "Here",
        TargetObjectVar = "Nothing", OrientTowardsVar = "Prey", Flags = 0, SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = true } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnESecond",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
    { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Middle", Speed = 0, SpeedVar = "Speed", Gravity = 0, MoveBackBy = 0,
        MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
        IdealDistance = 0 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
  } },
  { Function = BBMath, Params = { Src1Var = "Back", Src1Value = 0, Src2Value = 180, DestVar = "Back", MathOp = MO_ADD } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Prey", Distance = 75, OffsetAngle = 0, OffsetAngleVar = "Back",
      PositionVar = "Push" } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Prey", AttackerVar = "Owner", BuffName = "QuinnEBump" }, SubBlocks = {
    { Function = BBMove, Params = { UnitVar = "Prey", TargetVar = "Push", Speed = 250, Gravity = 20, MoveBackBy = 0,
        MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION,
        IdealDistance = 75 } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 2, SpellName = "QuinnE", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "QuinnE" } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Prey", Damage = 0,
      DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
}
