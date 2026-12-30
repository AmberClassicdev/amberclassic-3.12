-- NOT RETAIL. The siege minion and the turrets. The 1.0.0.132 script doubles what a siege minion deals to a turret and halves what a turret
-- deals to it; the 3.12 script ships without code and the 132 one runs. V3.5 notes: 70% damage taken, from 50%, and 150% dealt, from 200%.
-- 18 replays of 3.12: a turret shot takes attack damage x 1.2 x 0.7 off a siege minion (684 of 692 shots alone on their target), and a siege
-- minion takes attack damage x 0.5 off a turret (17 of 21, 0.48 for the 4 others), the plain dr_UnitToBuilding of any minion. The replays win
-- over the 150% of the notes: no bonus is left.
Patches = {
  { Global = "CharOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src1Value = 2, DestVar = "DamageAmount" }, Set = { Src1Value = 1 } },
  { Global = "CharOnBeingHitBuildingBlocks", Function = "BBMath", Where = { Src1Value = 0.5, DestVar = "DamageAmount" }, Set = { Src1Value = 0.7 } },
}
