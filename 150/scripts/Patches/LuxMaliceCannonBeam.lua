-- NOT RETAIL. LuxMaliceCannonBeam (1.0.0.132 script): the beam's far end is 190 above the ground, the height of the far cube's "top" bone
-- (LuxMaliceCannon_beam, 101 of 106 in the 3.11 and 3.12 replays, its target point on the ground).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "LuxMaliceCannon_beam.troy" },
    Set = { PosHeight312 = 190 }, Count = 4 },
}
