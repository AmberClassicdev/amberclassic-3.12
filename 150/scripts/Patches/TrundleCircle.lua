-- NOT RETAIL. TrundleCircle (1.0.0.132 script) in 3.12: the pillar interrupts the channels of the enemies it pushes (patch notes V3.6) and slows with its own buff
-- (TrundleCircleSlow, preloaded by the 3.12 script). Patch notes V3.8: "Slow refresh rate reduced to 0.25 seconds"; the script renews it at every
-- update, for 0.3 seconds (54 adds and every renewal of Riot's 3.11 server, one game).
-- The same server pushes the enemies with TrundleWallBounce (22 adds on 5 champions and minions) and Trundle's side with GlobalWallPush; both are Knockback.
-- 3.12 effects: the names are those the 3.12 file preloads; the only effects the 3.12 file preloads for these creates. Not seen in a replay (no 3.12 replay of the champion with this spell).
-- Patch notes V3.5: the push no longer stops a movement that nothing can stop. Those carry UnstoppableForceMarker (Malphite's and Nocturne's ultimates).
-- trundle_e_plagueblock on the pillar, beside the ring (15 of 15).
-- The pillar's model is drawn: its first state word is 0x412000, without the 132 script's NoRender (26 of 26 pillars, one game of 3.11).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetStatus", Where = { Status = SetNoRender }, Count = 1, Set = { SrcValue = false } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBApplyDamage", Where = { AttackerVar = "Attacker" }, Count = 1, Before = {
    { Function = BBStopChanneling, Params = { CasterVar = "Unit", StopCondition = ChannelingStopCondition_Cancel, StopSource = ChannelingStopSource_StunnedOrSilencedOrTaunted } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Slow" }, Count = 1, Set = { BuffName = "TrundleCircleSlow", BuffAddType = BUFF_RENEW_EXISTING, MaxStack = 1, Duration = 0.3 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "GlobalWallPush", BuffType = BUFF_Internal }, Count = 1, Blocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Unit", BuffName = "UnstoppableForceMarker" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Unit", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
        { Function = "Matched", Set = { BuffName = "TrundleWallBounce", BuffType = BUFF_Knockback } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched", Set = { BuffType = BUFF_Knockback } } } },
    } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "trundle_PlagueBlock_green.troy" }, Count = 1, Blocks = {
    { Function = "Matched", Set = { EffectName = "trundle_e_green.troy", EffectNameForOtherTeam = "trundle_e_red.troy" } },
  } },
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Other3", EffectName = "trundle_e_plagueblock.troy", Flags = 0, EffectIDVar = "Block", TargetObjectVar = "Other3", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
