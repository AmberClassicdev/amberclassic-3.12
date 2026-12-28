-- NOT RETAIL. XerathArcaneBarrageWrapperExt (1.0.0.132 script). Riot's server names the extra slot before it casts from it: in the 1.0.0.151 replay 462aa71d (the
-- only one with Xerath; the 151 notes say nothing of him) a ChangeSlotSpellData of slot 44 (extra slot 2), "XerathArcaneBarrage", goes out with each Arcane Barrage (17 times).
-- The 1.0.0.132 script casts from the extra slot without naming it.
-- Choice: that replay has no Arcane Barrage cast in Locus of Power; this form casts the same spell from the same extra slot, so it names it too.
-- 3.12: the ground warning of each Arcane Barrage is drawn by this cast, on no unit, at the point aimed at, and ends by itself (30 of 30 in the
-- replays, 0.00 to 0.03 s after the cast); the 132 script draws it on the launcher once it has spawned, 0.27 s after the cast (XerathArcaneBarrage.lua).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellCast", Where = { SlotType = ExtraSlots },
    Before = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID312" } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "TargetPos", EffectIDVar = "Warning312", EffectID2Var = "WarningRed312",
        EffectName = "Xerath_E_cas_green.troy", EffectNameForOtherTeam = "Xerath_E_cas_red.troy", FOWTeamOverrideVar = "TeamID312", FOWVisibilityRadius = 10,
        SendIfOnScreenOrDiscard = true, SpecificUnitOnlyVar = "Nothing", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false } },
      { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "XerathArcaneBarrage",
      TargetVar = "Owner" } } } },
}
