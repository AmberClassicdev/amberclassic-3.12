-- NOT RETAIL: written for Amberline (150/scripts/README.md). Glacial Prison (R), 3.12.0.258: the throw. The bola always flies its whole
-- range, so the click only gives the direction. SejuaniGlacialPrisonCast is cast in the same frame (Riot). The viewless minion Riot places
-- at her feet when the click is beyond 1000 (3.12 only) has no visible use and is not made. She gives sight of 30 around herself
-- for 1 s from the click (3.11 and 3.12 replays, 22 of 22).
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TargetVar = "Owner", Radius = 30, TeamVar = "TeamID", Duration = 1,
      RevealSteath = false, RevealSpecificUnitOnlyVar = "Nothing", BubbleIDVar = "Seen" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = true,
      UpdateAutoAttackTimer = false } },
}
