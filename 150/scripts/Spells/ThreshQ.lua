-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Sentence (Q), 3.12.0.258. Its cast is ThreshQInternal's (Riot: extra
-- slot 5, 0.5 s of wind-up), then ThreshQMissile flies 1100 and stops at the first unit: Effect1 (+ Coefficient x ability power) and 1.5 s
-- of stun. He does not move or attack until the scythe lands or comes back (RiotZed, 4.17 replays). The slot is ThreshQLeap while the stun
-- lasts, 0.5 s after the hit at the earliest on a champion and at once on another unit; the cooldown of a hit is the full one less
-- Effect4 (3) s, counted from the hit (3.12 and 3.13 replays, 48 of 48; 3.11 took nothing off). The buff of the same name is the stun: twice, 0.13 and 0.72 s after the hit, the unit is
-- dragged 166 toward Thresh at 855 (Riot).
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1100, OffsetAngle = 0, PositionVar = "ThreshQEnd",
      PositionVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ThreshQStruck", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQSelfRoot",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 1.3, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "ThreshQInternal",
      TargetVar = "Owner" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "ThreshQEnd", PosVarTable = "CharVars",
      EndPosVar = "ThreshQEnd", EndPosVarTable = "CharVars", OverrideCastPosition = false, SlotNumber = 5, SlotType = ExtraSlots,
      OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = false,
      UseAutoAttackSpell = false, ForceCastingOrChannelling = true, UpdateAutoAttackTimer = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 400, TargetVar = "Owner", Duration = 20,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Owner", Duration = 20,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Bare",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
  { Function = BBSetVarInTable, Params = { DestVar = "Pulls", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Pulse", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Q_stab_tar.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Q_whip_pull_beam.troy", BindObjectVar = "Owner", BoneName = "Head",
      TargetObjectVar = "Attacker", TargetBoneName = "R_HAND", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
      FacesTarget = true } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Src2Var = "Pulse", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Pulse", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.066, DestVar = "Pulse",
        DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Sickle_Null", ScaleTime = 0, TargetVar = "Attacker", Loop = false,
        Blend = true, Lock = false, Riot150Standup = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Pulls", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Pulls", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_PULL1", ScaleTime = 0, TargetVar = "Attacker", Loop = false,
          Blend = true, Lock = false, Riot150Standup = true } },
      { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "ThreshPos" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Q_Pull_Sound.troy", BindObjectVar = "Nothing",
          PosVar = "ThreshPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
      { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Attacker", PointVar = "FromHere", DestVar = "Gap" } },
      { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 100, DestVar = "Step", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Step", Src1Value = 0, Src2Value = 166, DestVar = "Step", MathOp = MO_MIN } },
      { Function = BBIf, Params = { Src1Var = "Step", Value2 = 5, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "ThreshPos", OutputAngleVar = "Side" } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Step", OffsetAngle = 0,
            OffsetAngleVar = "Side", PositionVar = "Pull" } },
        { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Pull", Speed = 855, Gravity = 0, MoveBackBy = 0,
            MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
            IdealDistance = 0 } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Pulls", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.69, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "ThreshQLeap" }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Pulls", DestVarTable = "InstanceVars", SrcValue = 2 } },
        { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_PULL2", ScaleTime = 0, TargetVar = "Attacker", Loop = false,
            Blend = true, Lock = false, Riot150Standup = true } },
        { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "ThreshPos" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Q_Pull_Sound.troy", BindObjectVar = "Nothing",
            PosVar = "ThreshPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
        { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Attacker", PointVar = "FromHere", DestVar = "Gap" } },
        { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 100, DestVar = "Step", MathOp = MO_SUBTRACT } },
        { Function = BBMath, Params = { Src1Var = "Step", Src1Value = 0, Src2Value = 166, DestVar = "Step", MathOp = MO_MIN } },
        { Function = BBIf, Params = { Src1Var = "Step", Value2 = 5, CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "ThreshPos", OutputAngleVar = "Side" } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Step", OffsetAngle = 0,
              OffsetAngleVar = "Side", PositionVar = "Pull" } },
          { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Pull", Speed = 855, Gravity = 0, MoveBackBy = 0,
              MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
              IdealDistance = 0 } },
        } },
      } },
    } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetStunned } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Sight", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bare", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "ThreshQHeld", ResetDuration = 0 } },
}
