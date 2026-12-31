-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Apprehend: Darius pulls every enemy in the cone in front of him (the record's CastConeAngle 25 to each side, CastConeDistance 550) towards
-- himself. A pulled unit cannot move, attack or cast while it flies (1800 units/s, as Rocket Grab's pull) and is released when it lands.
-- The pulled unit's buff is this script (BuffName "Stun" in the 150 record), 1 s at most: the duration Riot's 150/151 servers put in its BuffAdd2
-- (222 of 251; the rest shorter, tenacity).
-- When the point 50 short of Darius is inside terrain (Darius against a wall, the enemy behind it), the pull goes to Darius's own point
-- (Riot150TargetWhenBlocked): without it the unit did not move at all. Where Riot's server lands it there is not measured (choice).
-- The pull ends 50 units from Darius at 1800 with gravity 5 (Riot's 1.0.0.150/151 servers, 276 pulls: start 0.32-0.41 s after the cast
-- answer, end 48-52 units from Darius's centre). The record's MissileSpeed (1500) is not the pull: the spell launches no missile.
-- The bump: 0.05 s after landing, Riot sends a second dash of the same unit straight away from Darius, keeping its facing
-- (165 of 175 pulled champions, 110 of 113 other units): a champion hops 30 units in 0.375 s with gravity 21, any other unit 120 in
-- 0.5 s with gravity 15. The buff (the stun) leaves when the bump lands (median 0.05 s after). Riot's bump is longer when units crowd
-- (champions up to ~120, minions up to ~290); that spreading is not reproduced: each unit takes the lone distance (choice, no rule found).
-- TargetExecute runs once per unit of the engine's cone (Cone.Units, the unit's width included): those of the start of the cast, wherever they
-- went during the 0.32 s windup, and those in it when the windup ends. Riot's servers (510 casts, 1.0.0.150 to 154): 642 of the 660 units
-- in the cast answer's target list were pulled, and so were units that walked in during the windup.
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  -- 3.12: the steam of the pull, once for a cast (TargetExecute).
  { Function = BBSetVarInTable, Params = { DestVar = "Steam312", DestVarTable = "CharVars", SrcValue = 0 } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "darius_e_tar.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "darius_e_tar_02.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "chest", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Nothing" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "darius_e_tar_unit_trail.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "C_BuffBone_Glb_Center_Loc", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "DariusAxeGrabCone", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Knockback, Duration = 1, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
  } },
  -- 3.12: skin 2 lets steam out of its two pipes with the pull (17 of 17 casts that caught someone, replay of 3.11).
  { Function = BBIf, Params = { Src1Var = "Steam312", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Steam312", DestVarTable = "CharVars", SrcValue = 1 } }, { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } }, { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_atomic_mist_03.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_CSTM_BL_CAPEPIPE", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_atomic_mist_03.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_CSTM_BR_CAPEPIPE", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_e_activate_zaunknight.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } }, } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "LandPos" } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = false } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "LandPos", Speed = 1800, Gravity = 5, IdealDistance = 0, MoveBackBy = 50, MovementType = FURTHEST_WITHIN_RANGE, Riot150TargetWhenBlocked = true, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION } },
}
-- The bump flash goes with the hop: Riot's server took it down 0.3 to 0.6 s after making it (270 of 271, 1.0.0.150/151 replays).
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Bump", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = true } },
}
-- The pulled unit lands: darius_axegrab_collision.troy (preloaded by the 1.0.0.150 stub: a flash with the DariusAxeGrabConeBump sound).
-- Choice: the stub does not say when it plays; the bump of a pulled unit is its landing at Darius's feet.
-- First move end = the pull: play the bump flash and hop away from Darius. Second move end = the hop: release the unit.
BuffOnMoveEndBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Bumped", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bumped", DestVarTable = "InstanceVars", SrcValue = true } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "darius_axegrab_collision.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
          BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner",
          EffectIDVar = "Bump", EffectIDVarTable = "InstanceVars" } },
      -- Distance + the distance of the two centres: the hop is the literal distance (BBMoveAway counts from the centre of AwayFrom).
      { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "AwayPos" } },
      { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "AwayPos", DestVar = "Centre" } },
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBMoveAway, Params = { UnitVar = "Owner", AwayFromVar = "Attacker", Distance = 30, DistanceVar = "Centre", Speed = 80, Gravity = 21, IdealDistance = 0, DistanceInner = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBMoveAway, Params = { UnitVar = "Owner", AwayFromVar = "Attacker", Distance = 120, DistanceVar = "Centre", Speed = 240, Gravity = 15, IdealDistance = 0, DistanceInner = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
      } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
