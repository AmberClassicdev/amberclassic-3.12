-- NOT RETAIL. The super minion takes 70% of a turret's attack, from 50% (V3.5 notes). The 1.0.0.132 script halves it; the 3.12 script ships
-- without code and the 132 one runs. 18 replays of 3.12: attack damage x 1.2 x 0.7 in 35 of 48 shots alone on their target, 0.80 to 0.81 in 11.
Patches = {
  { Global = "CharOnBeingHitBuildingBlocks", Function = "BBMath", Where = { Src1Value = 0.5, DestVar = "DamageAmount" }, Set = { Src1Value = 0.7 } },
}
