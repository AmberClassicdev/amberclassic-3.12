-- NOT RETAIL. OdinGuardianSpellAttackCast (1.0.0.132 script): a capture point's shot leaves its crystal with the cast frame, 0.52 s after the cast
-- answer (614 of 614 in the 3.11 replays of the Crystal Scar). The 132 script lets the shot wait its own 0.5 s as well.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellCast", Count = 1, Set = { FireWithoutCasting = true } },
}
