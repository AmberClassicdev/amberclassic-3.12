-- NOT RETAIL. RivenKnockback, the push of Broken Wings' third strike (1.0.0.132 script). Riot's 1.0.0.151/152 servers (0x61 after the
-- third cast, patches 151 and 152 did not touch Riven) push every unit 174 to 176 units in 0.5 s, gravity 10, whatever its radius (champions
-- of 65 and 80, minions) and its distance. So the push counts from the distance of the two centres: 175 more than it, not 225 more than the
-- gap between the bodies, which gives 95 on a champion and 112 on a minion.
-- 3.12: patch notes V3.10a, the third strike knocks up instead of knocking back. 3.12 replays (4 games, 295 hits): the units fly straight away from
-- Riven at 150, gravity 15, for 75 units in 0.5 s (60 units in 0.4 s on about half the strikes; what decides it was not found, so 75 is used), and
-- the units keep their facing (295 of 295); the buff lasts 0.3 s (RivenTriCleaveDamage; 0.25 s of another type in one of the games).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBDistanceBetweenObjects", Where = { DestVar = "Dist" }, Count = 1, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "AwayPos" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "AwayPos", DestVar = "Dist" } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "Dist", Src1Value = 225 }, Count = 1, Set = { Src1Value = 75 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMoveAway", Count = 1, Set = { Speed = 150, Gravity = 15, IdealDistance = 75,
      MovementOrdersFacing = KEEP_CURRENT_FACING } },
}
