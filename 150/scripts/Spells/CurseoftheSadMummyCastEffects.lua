-- Amumu, Curse of the Sad Mummy (R): the ground effect of the cast (see Patches/CurseoftheSadMummy.lua). NOT RETAIL: written for Amberline.
-- cursebandages_cas1 loops; it stays where he cast for the 2 s of the buff.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Owner", EffectName = "cursebandages_cas1.troy", Flags = 0,
      EffectIDVar = "CastFx", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "CastFx", EffectIDVarTable = "InstanceVars" } },
}
