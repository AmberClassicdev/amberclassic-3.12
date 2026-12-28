-- NOT RETAIL. The reveal of a Twin Shadows ghost (Spells/ItemWraithCollar.lua): the holder is seen by the user's team, stealth included,
-- for 2.5 seconds.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Owner", Duration = 2.5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Owner", RevealSteath = true, BubbleIDVar = "Bubble",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "global_watched.troy", BindObjectVar = "Owner", BoneName = "Head", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bubble", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
}
