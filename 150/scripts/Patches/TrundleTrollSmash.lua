-- NOT RETAIL. TrundleTrollSmash (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads. Riot's 3.11 server (one game, 71 Chomps): trundle_q_trollsmash_buf on the jaw bone each
-- time, and temp_trundle_q_ampedq beside it when TrundleQ still runs (68 of 71 follow that rule, the other three are without the effect). Its id is kept
-- past the buff: it is removed at the end of TrundleTrollSmash and at the end of TrundleQ.
Patches = {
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
