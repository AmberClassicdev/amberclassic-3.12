-- NOT RETAIL. TrundleTrollSmash (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads. Riot's 3.11 server (one game, 71 Chomps): trundle_q_trollsmash_buf on the jaw bone each
-- time, and temp_trundle_q_ampedq beside it when TrundleQ still runs (68 of 71 follow that rule, the other three are without the effect). Its id is kept
-- past the buff: it is removed at the end of TrundleTrollSmash and at the end of TrundleQ.
-- 3.11 server: Chomp bites turrets and buildings too (3 of 3), so the two conditions on the target look at Trundle himself and let all pass.
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, Count = 1, Set = { Src1Var = "Owner" } },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, Count = 1, Set = { Src1Var = "Owner" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Trundle_TrollSmash_buf.troy" }, Count = 1, Blocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "TrundleQ" }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "temp_trundle_q_ampedq.troy", BindObjectVar = "Owner", BoneName = "jaw", TargetObjectVar = "Owner", Flags = 0,
          EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = "Matched", Set = { EffectName = "trundle_q_trollsmash_buf.troy", BoneName = "jaw" } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars" } },
  } },
}
