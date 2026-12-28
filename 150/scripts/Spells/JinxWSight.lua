-- NOT RETAIL: written for Amberline (150/scripts/README.md). Seen by Zap!, stealth included (wiki, October 2013): two sights of 100, one of
-- them against stealth, until the buff ends (Riot, 230 hits).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 100, TargetVar = "Owner", Duration = 20,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 100, TargetVar = "Owner", Duration = 20,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Bare",
      BubbleIDVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Sight", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Bare", BubbleIDVarTable = "InstanceVars" } },
}
