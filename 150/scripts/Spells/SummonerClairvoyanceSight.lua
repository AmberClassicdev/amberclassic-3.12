-- NOT RETAIL. SummonerClairvoyanceSight: a champion seen by a Clairvoyance with Summoner's Insight stays in sight for 5 seconds
--   (Patches/SummonerClairvoyance.lua). The release ships the name, the icon and the effect; client text: "[client text]" Reconstruction: a small circle of sight carried by the champion, as RevealWard does in 1.0.0.132; it does not
--   show a stealthed champion.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "SightTeam" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "SightTeam", Radius = 10, TargetVar = "Owner", Duration = 5, SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "BubbleID", BubbleIDVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "BubbleID", BubbleIDVarTable = "InstanceVars" } },
}
