-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only). The descriptions follow the English tooltips of the 150 client era (fontconfig_en_US 0.0.0.112).
-- Onslaught of Shadows: Hecarim charges toward the point, 300 to 1000 units away, at 1100 a second (HecarimUltSound, sent as a hidden
-- CombatEnchancer of 2 s as Riot's server sent it, carries the move), and five spectral riders (HecarimUltMissile, ExtraSpell5) run
-- in a V: each enemy they strike takes Effect1 (100/200/300) + Coefficient (0.8) ability power magic damage once. Where Hecarim stops, a shockwave deals Effect3 (50/125/200) +
-- Coefficient2 (0.4) ability power magic damage to the enemies within 300 (CastRadius) and makes them flee for Effect2 (1) s.
-- The rider layout, the landing and the buff are measured on Riot's 1.0.0.151 traffic; the speed is the RiotZed 4.17 kit's; the
-- closer-is-faster flee of 1.0.0.144 is not written. The riders' 0.8 and the shockwave's 0.4 are the 150 record's, which the 150 tooltip reads (@CharAbilityPower@), and LoL Wikia,
-- Hecarim, rev 1449583 (2012-11-05) has the same: "(+ 80% AP)" for the charge, "(+ 40% AP)" for the shockwave (the wiki's V3.8 entry,
-- which gives 0.4 as the ratio replaced then, speaks of the shockwave).
-- 3.12: only the riders deal damage (patch notes V3.8); the shockwave makes enemies flee.
SelfExecuteBuildingBlocks = {
  -- He runs with Spell4 from the cast to the landing (Riot's 1.0.0.150 to 152 replays, 63 of 63; HecarimUltSound.lua gives it back).
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell4", OwnerVar = "Owner" } },
  -- Gragas's gragas_bodySlam_cas.troy, on him in 1.0.0.151, is in none of the 20 casts of the 3.11 and 3.12 replays.
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Reach" } },
  { Function = BBMath, Params = { Src1Var = "Reach", Src1Value = 0, Src2Value = 300, MathOp = MO_MAX, DestVar = "Reach" } },
  { Function = BBMath, Params = { Src1Var = "Reach", Src1Value = 0, Src2Value = 1000, MathOp = MO_MIN, DestVar = "Reach" } },
  -- The charge ends on the clamped point itself. Riot's 1.0.0.151 dashes: 13 clicks between 300 and 1000 units away, all landed within 2 units of
  -- the click; the longer ones ran 997 to 1000 from where he stood. (An earlier reading, 55 short, took the packet's first path point for
  -- his departure; that point is already 0.05 s along the way, 55 units at this speed.)
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0, PositionVar = "Landing" } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "Landing", SrcVar = "Landing" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Rider", Effect = 1 } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1 } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "AbilityPower" } },
  { Function = BBMath, Params = { Src1Var = "AbilityPower", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "RiderBonus" } },
  { Function = BBMath, Params = { Src1Var = "Rider", Src1Value = 0, Src2Var = "RiderBonus", Src2Value = 0, MathOp = MO_ADD, DestVarTable = "CharVars", DestVar = "RiderDamage" } },
  { Function = BBGetSpellEffect, Params = { DestVarTable = "NextBuffVars", DestVar = "FearDuration", Effect = 2 } },
  { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellLevel, OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SpellSlotValue = 3, DestVar = "Level" } },
  -- Riot's 1.0.0.151 traffic (150/replays/151, 41 casts): five HecarimUltMissile riders in a V behind Hecarim, in his frame (lateral,
  -- forward): the middle one from (0, -25) to (0, 1500), the others from (+-100, -143) to (+-93, 1357) and from (+-201, -287) to (+-186, 1213).
  -- 3.11: the riders leave middle, right, left, outer right, outer left; Arcade Hecarim (skin 4) has a missile of its own for each (28 of 28).
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 25.0, OffsetAngle = 180.00, PositionVar = "RiderStart" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1500.0, OffsetAngle = 0.00, PositionVar = "RiderEnd" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "HecarimUltMissileSkn4C", TargetVar = "Owner" } } } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RiderEnd", EndPosVar = "RiderEnd", OverrideCastPosVar = "RiderStart", OverrideCastPosition = true, SlotType = ExtraSlots, SlotNumber = 4, OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 174.5, OffsetAngle = 145.03, PositionVar = "RiderStart" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1360.2, OffsetAngle = 3.92, PositionVar = "RiderEnd" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "HecarimUltMissileSkn4R1", TargetVar = "Owner" } } } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RiderEnd", EndPosVar = "RiderEnd", OverrideCastPosVar = "RiderStart", OverrideCastPosition = true, SlotType = ExtraSlots, SlotNumber = 4, OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 174.5, OffsetAngle = -145.03, PositionVar = "RiderStart" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1360.2, OffsetAngle = -3.92, PositionVar = "RiderEnd" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "HecarimUltMissileSkn4L1", TargetVar = "Owner" } } } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RiderEnd", EndPosVar = "RiderEnd", OverrideCastPosVar = "RiderStart", OverrideCastPosition = true, SlotType = ExtraSlots, SlotNumber = 4, OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 350.4, OffsetAngle = 144.99, PositionVar = "RiderStart" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1227.2, OffsetAngle = 8.72, PositionVar = "RiderEnd" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "HecarimUltMissileSkn4R2", TargetVar = "Owner" } } } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RiderEnd", EndPosVar = "RiderEnd", OverrideCastPosVar = "RiderStart", OverrideCastPosition = true, SlotType = ExtraSlots, SlotNumber = 4, OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 350.4, OffsetAngle = -144.99, PositionVar = "RiderStart" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1227.2, OffsetAngle = -8.72, PositionVar = "RiderEnd" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "HecarimUltMissileSkn4L2", TargetVar = "Owner" } } } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "RiderEnd", EndPosVar = "RiderEnd", OverrideCastPosVar = "RiderStart", OverrideCastPosition = true, SlotType = ExtraSlots, SlotNumber = 4, OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HecarimUltSound", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_CombatEnchancer, Duration = 2, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0, IsHiddenOnClient = true } },
}
