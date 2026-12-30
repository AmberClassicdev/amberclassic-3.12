-- NOT RETAIL. Vilemaw's reward (1.0.0.150, the new Twisted Treeline): the buff Vilemaw carries from its spawn (CharScriptTT_Spiderboss)
-- whose death hands Crest of Crushing Wrath (TT_BossBuff, the buff this stub preloads) to every living champion of the killer's team for
-- 120 seconds: "Once defeated, Vilemaw will grant all living members of the killing team the Crest of Crushing Wrath" (LoL wiki, page
-- Vilemaw, revision of 8 November 2012); duration 2:00 (page Crest of Crushing Wrath, 4 November 2012). Written as the Baron's 1.0.0.132
-- ResistantSkin BuffOnDeath writes Exalted with Baron Nashor.
PersistsThroughDeath = true
NonDispellable = true
BuffOnDeathBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "TeamID", Value2 = TEAM_ORDER, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBForEachChampion, Params = { IteratorVar = "Unit", Team = TEAM_ORDER, InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Unit", BuffName = "TT_BossBuff", BuffAddType = BUFF_RENEW_EXISTING,
          StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 120, BuffVarsTable = "NextBuffVars",
          TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "TeamID", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBForEachChampion, Params = { IteratorVar = "Unit", Team = TEAM_CHAOS, InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Unit", BuffName = "TT_BossBuff", BuffAddType = BUFF_RENEW_EXISTING,
          StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 120, BuffVarsTable = "NextBuffVars",
          TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
-- 3.12: a champion inside Vilemaw is pushed out. On foot nobody gets in (the bodies stop at about 222 from the centre, on Riot's servers as here), a
-- dash that ends on Vilemaw does (its landing is Vilemaw's centre), and Riot's server then moves the champion out.
-- Measured on the 22 spectator replays of the map that show Vilemaw (3.03 and 3.10; no 3.12 replay of the map is known, and the notes of V3.11 and
-- V3.12 change nothing on Vilemaw): 15 pushes in 10 games, a dash (0x63) that ends 299 to 302 from the centre, at the champion's own movement
-- speed (12 champions, 370 to 480), gravity 5, the facing kept, 0.06 to 0.26 s after the champion got in; the champion goes back to its attack right after.
-- They started 19 to 119 from the centre; champions stood at 157 (3.8 s), 182 and 193 without being pushed.
-- Reconstruction (the client ships no code for it): the pass every 0.25 s (from the delays), the limit of 125 (between 119 and 157), and the end's
-- direction, drawn evenly within 60 degrees of Vilemaw's front (the 15 ends lie from -54 to +53 degrees, whatever side the champion was on).
-- A champion whose dash is not over is left for a later pass (no push cut a dash short in the replays).
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "PushOut", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Centre" } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 125, Flags = "AffectEnemies AffectHeroes ",
          IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Depth", ObjectVar = "Unit", PointVar = "Centre" } },
        { Function = BBIf, Params = { Src1Var = "Depth", Value2 = 125, CompareOp = CO_LESS_THAN }, SubBlocks = {
          -- A point drawn between 0 and 120 from the centre: its distance, evenly drawn, less 60 is the angle.
          { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 120, InnerRadius = 0, ResultVar = "Draw" } },
          { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Angle", ObjectVar = "Owner", PointVar = "Draw" } },
          { Function = BBMath, Params = { Src1Var = "Angle", Src1Value = 0, Src2Value = 60, DestVar = "Angle", MathOp = MO_SUBTRACT } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 300, OffsetAngle = 0, OffsetAngleVar = "Angle", PositionVar = "OutPos" } },
          { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Unit", DestVar = "MoveSpeed" } },
          { Function = BBMove, Params = { UnitVar = "Unit", TargetVar = "OutPos", Speed = 0, SpeedVar = "MoveSpeed", Gravity = 5, MoveBackBy = 0,
              MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = POSTPONE_CURRENT_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
              IdealDistance = 0, Riot312NotWhileDashing = true } },
        } },
      } },
    } },
  } },
}
