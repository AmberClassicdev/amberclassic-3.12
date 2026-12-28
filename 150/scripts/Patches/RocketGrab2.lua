-- NOT RETAIL. RocketGrab2 (1.0.0.132 script) with the effects of 3.12.
-- 3.12: the unit pulled is seen by Blitzcrank's team, 100 around it for 0.6 s (22 of 22 in the replays; patch notes V1.0.0.154).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "SeerTeam" } },
    { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "SeerTeam", Radius = 100, TargetVar = "Owner", Duration = 0.6, SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  } },
}
