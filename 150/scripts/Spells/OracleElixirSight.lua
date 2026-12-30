-- NOT RETAIL. Oracle's Elixir. Client text of 3.12: "[client text]" The replays give the
-- buff 300 seconds, on every use, and it outlives a death; the replays are followed, not the "4 minutes" of the text. Riot's 3.12 replays:
-- the vision that finds stealth has a radius of 600 (26 uses of 26; the 1.0.0.132 script has 750).
-- The replays also show the server draw elixirsight_aura_02 on the holder's head with the buff (44 uses of 45 in 3.11 and 3.12), beside the one the client
-- draws from the buff itself.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PermeatesThroughDeath = true
AutoBuffActivateEffect = "ElixirSight_aura_02.troy"
AutoBuffActivateAttachBoneName = "head"
NonDispellable = true
PersistsThroughDeath = true
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Target", BuffName = "OracleElixirSight",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 300, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 600, TargetVar = "Owner", Duration = 25000,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Bubble",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "ElixirSight_aura_02.troy", BindObjectVar = "Owner", BoneName = "Head",
      TargetObjectVar = "Owner", TargetBoneName = "Head", Flags = 0, EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  -- His own player also sees temp_oracleelixirring under him: only the recording player's own potions show it (3.12: 5 of 5).
  { Function = BBSpellEffectCreate, Params = { EffectName = "TEMP_OracleElixirRing.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = true, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bubble", BubbleIDVarTable = "InstanceVars" } },
}
