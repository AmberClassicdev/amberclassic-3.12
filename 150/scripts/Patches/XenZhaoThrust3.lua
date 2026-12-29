-- NOT RETAIL. XenZhaoThrust3 (1.0.0.132 script: strike 3 of Three Talon Strike) with the 1.0.0.143 rework (notes of patch 1.0.0.143; Xin Zhao's
-- patch history on the League of Legends wiki, V1.0.0.143 "AD ratio increased to 120% AD from 100% AD"; his wiki page of October 2012:
-- "15 / 30 / 45 / 60 / 75 (+ 20% AD)" bonus per strike, "[client text]"; 150 tooltip
-- game_spell_tooltip_XenZhaoComboTarget): the strike adds 20% of his total attack damage, which a critical strike does not double (V1.0.0.148
-- fixed "bonus damage critically striking"), and takes 1 second off Battle Cry, Audacious Charge and Crescent Sweep.
-- 3.12: the third strike is a Knockup (144 adds, replays of 3.11 and 3.12).
-- 3.12 effects, from the replays of 3.11: skin 5 has xenziou_wind_chainattack03 on the unit in place of the plain burst.
-- 3.11 server: no Knockup on a turret (5 third strikes).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "HitResult", Value2 = HIT_Dodge }, Count = 1, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Struct312", SrcValue = 1 } },
    } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "Combo1Damage" },
    Before = {
      { Function = BBMath, Params = { Src1Var = "AttackDmg", Src1Value = 0, Src2Value = 0.2, DestVar = "ComboRatioDamage", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Combo1Damage", Src2Var = "ComboRatioDamage", Src1Value = 0, Src2Value = 0, DestVar = "Combo1Damage", MathOp = MO_ADD } },
    } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "OtherCooldown", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBMath, Params = { Src1Var = "OtherCooldown", Src1Value = 0, Src2Value = 1, DestVar = "OtherCooldown", MathOp = MO_SUBTRACT } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { Src = 0, SrcVar = "OtherCooldown", SlotNumber = 1, SlotType = SpellSlots,
      SpellbookType = SPELLBOOK_CHAMPION, OwnerVar = "Owner", BroadcastEvent = false } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "OtherCooldown", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBMath, Params = { Src1Var = "OtherCooldown", Src1Value = 0, Src2Value = 1, DestVar = "OtherCooldown", MathOp = MO_SUBTRACT } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { Src = 0, SrcVar = "OtherCooldown", SlotNumber = 2, SlotType = SpellSlots,
      SpellbookType = SPELLBOOK_CHAMPION, OwnerVar = "Owner", BroadcastEvent = false } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "OtherCooldown", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBMath, Params = { Src1Var = "OtherCooldown", Src1Value = 0, Src2Value = 1, DestVar = "OtherCooldown", MathOp = MO_SUBTRACT } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { Src = 0, SrcVar = "OtherCooldown", SlotNumber = 3, SlotType = SpellSlots,
      SpellbookType = SPELLBOOK_CHAMPION, OwnerVar = "Owner", BroadcastEvent = false } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "XenZhaoKnockup" }, Count = 1, Set = { BuffType = BUFF_Knockup } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "xenziou_wind_chainattack03.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "XenZhaoKnockup" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Struct312", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
}
