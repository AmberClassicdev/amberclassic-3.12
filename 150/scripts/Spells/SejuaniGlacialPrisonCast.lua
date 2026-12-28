-- NOT RETAIL: written for Amberline (150/scripts/README.md). Glacial Prison's bola, which leaves a quarter second after the click (Riot:
-- 0.23 to 0.26 s), and where it breaks: on the first champion, or at the end of its range. Every enemy within 450 (CastRadiusSecondary of
-- SejuaniGlacialPrison; Riot's furthest was 445) takes Effect1 + Coefficient x ability power, magic, and is stunned for Effect2 s of
-- SejuaniGlacialPrisonStart, or slowed by its Effect5 percent for as long when no champion was hit. This spell's own Effect2 is larger; the
-- replays show 1.25 and 1.5 s, the other record's and the tooltip's.
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "PrisonHit", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniGlacialPrisonCast",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 3, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}
