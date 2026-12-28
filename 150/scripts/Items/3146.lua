-- NOT RETAIL. Hextech Gunblade (3.12). Client text of 3.12: "UNIQUE Passive: +20% Spell Vamp", "[client text]" Riot's 3.12 replays: the slot is sent its
-- time less 3 (56.58), and -3.00 while it is ready; the active's own hit counts (60, then 56.58 after 0.39 seconds). @f1@ is 0.4 of the
-- ability power. The active is Spells/HextechGunblade.lua.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3146},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", Delta = 0.2 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Power" } },
  { Function = BBMath, Params = { Src1Var = "Power", Src1Value = 0, Src2Value = 0.4, DestVar = "Power", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Power", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = -3,
            Relative = true } },
      } },
    } },
  } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = -3,
            Relative = true } },
      } },
    } },
  } },
}
