-- NOT RETAIL: written for Amberline (150/scripts/README.md). A chunk of Zac: a hidden unit that hops from beside him to 300 to 450 from him
-- in 0.95 s, in no fixed direction (Riot: 79 hops), and lies there ZacW's Effect7 (7) s (Riot: gone 8.0 to 8.25 s after it appeared). Zac
-- takes it back within 150 of it (Riot: 346 pickups, most between 78 and 171 at the check) for 4 percent of his maximum health; an enemy
-- champion that near crushes it (the same distance is assumed for them).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Land", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Gone", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_Chunk.troy", BindObjectVar = "Owner",
        EffectNameForOtherTeam = "Zac_SKN1_Chunk_OT.troy", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx",
        EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "ZacChunk.troy", BindObjectVar = "Owner",
        EffectNameForOtherTeam = "ZacChunk_OT.troy", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx",
        EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
        FollowsGroundTilt = false, FacesTarget = false } },
    -- Seen by Zac's own player only (3.11: 200 of 200 chunks in the game he recorded, none in the four others).
    { Function = BBSpellEffectCreate, Params = { EffectName = "ZacChunk_SelfHighlight.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing",
        Flags = 0, EffectIDVar = "Glow", SpecificUnitOnlyVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = true,
        FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, SendsCaster = true } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 1 } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Land", PointVarTable = "InstanceVars",
        DestVar = "Hop" } },
    { Function = BBMath, Params = { Src1Var = "Hop", Src1Value = 0, Src2Value = 0.95, DestVar = "Speed", MathOp = MO_DIVIDE } },
    { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Land", TargetVarTable = "InstanceVars", Speed = 0, SpeedVar = "Speed",
        Gravity = 10, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
        MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0 } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 1.05, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 2 } },
      { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_W_Chunk_Timeout.troy", BindObjectVar = "Nothing",
            EffectNameForOtherTeam = "Zac_SKN1_W_Chunk_Timeout_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
            EffectIDVar = "Clock", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Chunk_Timeout.troy", BindObjectVar = "Nothing",
            EffectNameForOtherTeam = "Zac_W_Chunk_Timeout_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
            EffectIDVar = "Clock", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "ZacRebirthStart" }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "ZacRebirthActive" }, SubBlocks = {
          { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
          { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Attacker", PointVar = "FromHere", DestVar = "Gap" } },
          { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 150, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBGetPAROrHealth, Params = { DestVar = "Most", OwnerVar = "Attacker", Function = GetMaxHealth, PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Value = 0.04, DestVar = "Gain", MathOp = MO_MULTIPLY } },
            { Function = BBIncHealth, Params = { TargetVar = "Attacker", HealerVar = "Attacker", Delta = 0, DeltaVar = "Gain" } },
            { Function = BBPlayAnimation, Params = { AnimationName = "Pickup", ScaleTime = 0, TargetVar = "Attacker", Loop = false,
                Blend = false, Lock = false } },
            { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
            { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
            { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
            { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_W_Chunk_Splat.troy", BindObjectVar = "Nothing",
                  EffectNameForOtherTeam = "Zac_SKN1_W_Chunk_Splat_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
                  SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
                  FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
                  FacesTarget = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Chunk_Splat.troy", BindObjectVar = "Nothing",
                  EffectNameForOtherTeam = "Zac_W_Chunk_Splat_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
                  SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
                  FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
                  FacesTarget = false } },
            } },
            { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Heal.troy", BindObjectVar = "Attacker",
                TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
            { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_W_Chunk_Death.troy", BindObjectVar = "Nothing",
                  EffectNameForOtherTeam = "Zac_SKN1_W_Chunk_Death_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
                  SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
                  FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
                  FacesTarget = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Chunk_Death.troy", BindObjectVar = "Nothing",
                  PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                  SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
                  FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
            } },
            { Function = BBSetVarInTable, Params = { DestVar = "Gone", DestVarTable = "InstanceVars", SrcValue = 1 } },
            { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
          } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Gone", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "Owner", Range = 150,
          Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1, InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
        { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_ChunkCrushedByEnemySound.troy", BindObjectVar = "Nothing",
            PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
        { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_W_Chunk_Death.troy", BindObjectVar = "Nothing",
              EffectNameForOtherTeam = "Zac_SKN1_W_Chunk_Death_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
              SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
              FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
              FacesTarget = false } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Chunk_Death.troy", BindObjectVar = "Nothing", PosVar = "Here",
              TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBSetVarInTable, Params = { DestVar = "Gone", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Clock", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Gone", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_SKN1_W_Chunk_Death.troy", BindObjectVar = "Nothing",
          EffectNameForOtherTeam = "Zac_SKN1_W_Chunk_Death_OT.troy", PosVar = "Here", TargetObjectVar = "Nothing", Flags = 0,
          SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
          FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Zac_W_Chunk_Death.troy", BindObjectVar = "Nothing", PosVar = "Here",
          TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
          SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 1000000,
      DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}
