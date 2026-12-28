-- NOT RETAIL. LuxMaliceCannonMis (1.0.0.132 script) with the effects of 3.12.
-- 3.12: each champion the beam hits is seen by Lux's team, 250 around it for 1.5 s (22 hits in the replays, champions only).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LuxIlluminatingFraulein" }, Count = 1, Before = {
    { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = { { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "SeerTeam" } }, { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "SeerTeam", Radius = 250, TargetVar = "Unit", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } } } },
  } },
}
