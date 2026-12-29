-- NOT RETAIL. Tiger Stance's tooltip values: 15% of his attack damage and the Tiger Strike's share by rank (3.12 replay: 8.417 and 67.332 at 56.11 attack damage).
-- Spirit Guard (skin 3): a lane minion he kills dies with the effect of his stance (3.11 replay: 25 of 25, tiger, turtle and bear; phoenix has the same
-- name in the client), a young lizard with the small one (2 of 2). The large ones the 3.12 file preloads are in no replay: not sent.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", New = true, Value = {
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
