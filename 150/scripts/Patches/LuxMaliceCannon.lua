-- NOT RETAIL. Final Spark: the 1.0.0.132 script creates LuxMaliceCannon_beammiddle.troy unbound at 1650 units in front of Lux, with no
-- fog-of-war team and FOWVisibilityRadius 0, so our server sent it only to teams that see that exact point: an enemy hit by the beam who did
-- not see its middle got no beam middle (our trace from the enemy seat: 0/1). Riot's spectator stream carries it on every cast (1.0.0.151
-- replays 22/22 seen as enemy, 43/43 as ally; 1.0.0.150 replays 27/27); the 1.0.0.150 stub preloads it. The 151 notes change only the beam's
-- angle past the map's edge. Choice without source (which players Riot's server sent it to is not in a spectator replay): the point's sight
-- radius is half the beam, 1650, so a team that sees a point within 1650 of the middle (the whole beam) gets it.
-- 3.12: Lux's team sees the beam for 1.5 s from the cast: 400 around the point 145 ahead of her and around ten points 330 apart (19 of 19 casts in the replays).
-- 3.12: Steel Legion Lux (skin 5) has her own beam middle, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "LuxMaliceCannon_beammiddle.troy" },
    Set = { FOWVisibilityRadius = 1650 } },
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 145, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 330, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 660, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 990, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1320, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1650, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1980, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2310, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2640, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2970, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 3300, OffsetAngle = 0, PositionVar = "SightPos" } },
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "teamID", Radius = 400, PosVar = "SightPos", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "LuxMaliceCannon_beammiddle.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "luxmalicecannon_steellegion_beammiddle.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}
