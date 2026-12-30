-- NOT RETAIL. KhazixWLong: Void Spike once Spike Racks is evolved. Same script as KhazixW.lua.
-- NOT RETAIL. Void Spike, 1.0.0.150 (Kha'Zix released in 1.0.0.148). The globals are the 150 file's. Kha'Zix fires KhazixWMissile
-- (ExtraSpell1) toward the clicked point, as far as the missile's cast range; the spike explodes on the first enemy it hits
-- (KhazixWMissile.lua). khazix_w_cas_l.troy and khazix_w_cas_r.troy, which the 150 file preloads, are not sent: Riot's 1.0.0.151
-- servers never did (509 Void Spike casts in the 2012 replays).
-- Evolved Spike Racks (KhazixWLong, the same script): three spikes in a cone, 22 degrees apart (the RiotZed public source's angle; no 150
-- source gives one): the middle one is KhazixWMissile, the side ones KhazixWMissileSides (ExtraSpell2). A ready Unseen Threat is spent to
-- slow and damage every enemy struck (150 tooltip), and the three spikes are then KhazixWMissileSidesEnhanced (ExtraSpell3), the spell
-- whose 150 file preloads Unseen Threat's hit effect and slow; that all three are, and not the side ones only, is this file's reading of
-- the tooltip. A unit is struck once per cast, and Kha'Zix healed once, however many blasts reach them.
SelfExecuteBuildingBlocks = {
  {Function = BBGetCastSpellTargetPos, Params = {DestVar = "TargetPos"}},
  {Function = BBGetSpellEffect, Params = {DestVar = "Reach", DataField = "CastRange", SpellName = "KhazixWMissile"}},
  {Function = BBFaceDirection, Params = {TargetVar = "Owner", LocationVar = "TargetPos"}},
  {Function = BBGetPointByUnitFacingOffset, Params = {UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0, PositionVar = "SpikePos"}},
  -- The spike is aimed at the point of the cast, 850 ahead at most (119 casts of 119 in 3.11 and 3.12); it flies its full range.
  {Function = BBDistanceBetweenObjectAndPoint, Params = {ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Away"}},
  {Function = BBIf, Params = {Src1Var = "Away", Value2 = 850, CompareOp = CO_GREATER_THAN}, SubBlocks = {
    {Function = BBGetPointByUnitFacingOffset, Params = {UnitVar = "Owner", Distance = 850, OffsetAngle = 0, PositionVar = "TargetPos"}},
  }},
  {Function = BBGetSlotSpellInfo, Params = {DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
    OwnerVar = "Owner", Function = GetSlotSpellLevel}},
  {Function = BBSpellBuffRemove, Params = {TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KhazixWSelfHealing", ResetDuration = 0}},
  {Function = BBIsSpellEvolved, Params = {TargetVar = "Owner", SpellSlot = 1, DestVar = "Racks"}},
  {Function = BBIf, Params = {Src1Var = "Racks", Value2 = true, CompareOp = CO_EQUAL}, SubBlocks = {
    {Function = BBGetPointByUnitFacingOffset, Params = {UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 22, PositionVar = "LeftPos"}},
    {Function = BBGetPointByUnitFacingOffset, Params = {UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = -22, PositionVar = "RightPos"}},
    -- Patch notes V3.8: the evolved spikes neither spend nor apply Unseen Threat (KhazixWMissileSidesEnhanced is no longer fired).
    {Function = BBSpellCast, Params = {CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false}},
    {Function = BBSpellCast, Params = {CasterVar = "Owner", TargetVar = "Nothing", PosVar = "LeftPos", EndPosVar = "LeftPos",
      OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false}},
    {Function = BBSpellCast, Params = {CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RightPos", EndPosVar = "RightPos",
      OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false}},
  }},
  {Function = BBElse, Params = {}, SubBlocks = {
    {Function = BBSpellCast, Params = {CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false}},
  }},
}
