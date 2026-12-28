-- NOT RETAIL: written by hand (the client ships this script with its PreLoad only).
-- Noxian Guillotine landed. Patch notes V3.03: a kill lets Darius cast it again within 12 seconds, any number of times in succession; the client's
-- tooltip calls the buff DariusExecuteMulticast. 3.12 replays: 0.2 to 0.4 s after the kill the buff comes on for 12 s (type 2) with the cooldown sent
-- as 0, or it is renewed if it was already on; a cast that does not kill ends it 0.5 to 0.6 s after the cast. This buff is that delay.
-- Killed (set by DariusExecute): the target died of the hit.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Killed", RequiredVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Killed", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "darius_r_refresh_01.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
    -- 3.12 replays: with the refresh, 11 of 11.
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_r_activate_zaunknight.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Killed", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DariusExecuteMulticast", BuffAddType = BUFF_RENEW_EXISTING, BuffType = BUFF_CombatEnchancer, Duration = 12, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 3, Src = 0, BroadcastEvent = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DariusExecuteMulticast" } },
  } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "darius_r_refresh_01.troy" } },
  { Function = BBPreloadSpell, Params = { Name = "dariusexecutemulticast" } },
}
