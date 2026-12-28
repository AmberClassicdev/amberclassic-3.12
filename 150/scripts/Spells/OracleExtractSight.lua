-- NOT RETAIL. Oracle's Extract. Client text of 3.12: "[client text]" In no
-- 3.12 replay. Riot's 3.12 replays: the vision that finds stealth has a radius of 600 (26 uses of 26; the 1.0.0.132 script has 750).
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PermeatesThroughDeath = true
AutoBuffActivateEffect = "ElixirSight_aura_02.troy"
AutoBuffActivateAttachBoneName = "head"
NonDispellable = true
PersistsThroughDeath = false
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Target", BuffName = "OracleExtractSight",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 300, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 600, TargetVar = "Owner", Duration = 25000,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Bubble",
      BubbleIDVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bubble", BubbleIDVarTable = "InstanceVars" } },
}
