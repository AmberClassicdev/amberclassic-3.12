-- NOT RETAIL. Tiger Stance's tooltip values: 15% of his attack damage and the Tiger Strike's share by rank (3.12 replay: 8.417 and 67.332 at 56.11 attack damage).
-- Spirit Guard (skin 3): a lane minion he kills dies with the effect of his stance (3.11 replay: 25 of 25, tiger, turtle and bear; phoenix has the same
-- name in the client), a young lizard with the small one (2 of 2). The large ones the 3.12 file preloads are in no replay: not sent.
Patches = {
  -- Until his first stance he stands as a man: nine clips replaced at the start, given back just after the first stance (3.11 and 3.12, two games with
  -- the base look; only Spirit Guard's animation file holds the clips, and Riot's server names them for the others too).
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "Human312", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Summon312", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Attack_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "Attack2_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Dance", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Recall", OverrideAnim = "Idle_human", OwnerVar = "Owner" } },
  } },
  -- Spirit Guard (skin 3) calls the spirit of each stance (one 3.11 replay): his run is Summon in the bear stance (60 of 60) and in the tiger stance taken
  -- while he walks (28 of 28; not seen from a standstill), for 2.25 to 2.5 s, or until the tiger's first attack leaves; the turtle plays Summon at once
  -- (45 of 45). The phoenix was cast once, walking: nothing. The other skins run Run2 in the bear stance for the same time (270 of 270, base look).
  { Global = "CharOnSpellCastBuildingBlocks", Append = {
    { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
    { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "UdyrBearStance", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "UdyrTigerStance", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "UdyrTurtleStance", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 3 } },
    } },
    { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "UdyrPhoenixStance", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 4 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Stance312", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Human312", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Human312", DestVarTable = "CharVars", SrcValue = 0 } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Joke", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Dance", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OwnerVar = "Owner" } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Recall", OwnerVar = "Owner" } },
      } },
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
      { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Stance312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBPredictUnitPosition, Params = { UnitVar = "Owner", Time = 0.1, PositionVar = "Ahead312", MovingVar = "Moving312" } },
          { Function = BBIf, Params = { Src1Var = "Moving312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Stance312", SrcValue = 1 } },
          } },
        } },
        { Function = BBIf, Params = { Src1Var = "Stance312", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Summon", OwnerVar = "Owner" } },
          { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
          { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 2.25, DestVar = "Summon312", DestVarTable = "CharVars", MathOp = MO_ADD } },
        } },
        { Function = BBIf, Params = { Src1Var = "Stance312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBPlayAnimation, Params = { AnimationName = "Summon", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
        } },
      } },
      { Function = BBElseIf, Params = { Src1Var = "Stance312", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run2", OwnerVar = "Owner" } },
        { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
        { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 2.25, DestVar = "Summon312", DestVarTable = "CharVars", MathOp = MO_ADD } },
      } },
    } },
  } },
  { Global = "CharOnLaunchAttackBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "Summon312", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrTigerStance" }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Summon312", DestVarTable = "CharVars", SrcValue = 0 } },
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
      } },
    } },
  } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastSummon", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Summon312", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
        { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "Summon312", Src2VarTable = "CharVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Summon312", DestVarTable = "CharVars", SrcValue = 0 } },
          { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
        } },
      } },
    } },
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTooltip", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TipDamage" } },
      { Function = BBMath, Params = { Src1Var = "TipDamage", Src1Value = 0, Src2Value = 0.15, DestVar = "TipBonus", MathOp = MO_MULTIPLY } },
      { Function = BBSetVarInTable, Params = { DestVar = "TipRatio", SrcValueByLevel = { 1.2, 1.3, 1.4, 1.5, 1.6 } } },
      { Function = BBMath, Params = { Src1Var = "TipDamage", Src1Value = 0, Src2Var = "TipRatio", Src2Value = 0, DestVar = "TipStrike", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TipBonus", Index = 1, SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TipStrike", Index = 2, SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
  { Global = "CharOnKillUnitBuildingBlocks", New = true, Value = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "KilledTeam" } },
      { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Killed" } },
      { Function = BBIf, Params = { Src1Var = "KilledTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = { { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrTigerStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_minion_death_tiger.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrTurtleStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_minion_death_turtle.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrBearStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_minion_death_bear.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrPhoenixStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_minion_death_phoenix.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
        } } } },
      } },
      { Function = BBIf, Params = { Src1Var = "Killed", Value2 = "YoungLizard", CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrTigerStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_creep_death_tiger_small.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrTurtleStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_creep_death_turtle_small.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrBearStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_creep_death_bear_small.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrPhoenixStance" }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "udyr_spirit_creep_death_phoenix_small.troy", BindObjectVar = "Target", TargetObjectVar = "Owner", Flags = 0,
                SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
          } },
      } },
    } },
  } },
}
