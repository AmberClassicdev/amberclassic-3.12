-- NOT RETAIL. BlessingoftheLizardElder (1.0.0.132 script: the Lizard Elder's red buff) with the effects of 3.12.
Patches = {
  -- 3.12: as it passes on, the buff flies from the unit that fell to its new holder (BlessingOfTheLizardElderLines, the 3.12 buff's own preload; seen with
  -- 522 of the 526 buffs won in the 3.12 replays).
  { Global = "BuffOnDeathBuildingBlocks", Function = "BBSpellBuffAdd", Where = { TargetVar = "Attacker" }, Before = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Fell312" } },
    { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "BlessingOfTheLizardElderLines", TargetVar = "Attacker" } },
    { Function = BBSpellCast, Params = { CasterVar = "Attacker", TargetVar = "Attacker", PosVar = "Attacker", EndPosVar = "Attacker", OverrideCastPosition = true, OverrideCastPosVar = "Fell312", SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  { Global = "BuffOnDeathBuildingBlocks", Function = "BBSpellBuffAdd", Where = { TargetVar = "Caster" }, Before = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Fell312" } },
    { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "BlessingOfTheLizardElderLines", TargetVar = "Caster" } },
    { Function = BBSpellCast, Params = { CasterVar = "Caster", TargetVar = "Caster", PosVar = "Caster", EndPosVar = "Caster", OverrideCastPosition = true, OverrideCastPosVar = "Fell312", SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  -- Karthus, Lissandra and Morgana, who float, wear the larger ring (NeutralMonster_buf_red_offense_big, preloaded by the 3.12 file): all 45 of theirs in the 3.11 and
  -- 3.13 replays, no 3.12 one has them with the buff. Spirit Guard Udyr had it at times: left out, the condition is not known.
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NeutralMonster_buf_red_offense.troy" }, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Floats312", SrcValue = 0 } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Team312" } },
    { Function = BBGetChampionBySkinName, Params = { Skin = "Karthus", Team = TEAM_UNKNOWN, TeamVar = "Team312", DestVar = "Floating312" } },
    { Function = BBIf, Params = { Src1Var = "Floating312", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Floats312", SrcValue = 1 } } } },
    { Function = BBGetChampionBySkinName, Params = { Skin = "Lissandra", Team = TEAM_UNKNOWN, TeamVar = "Team312", DestVar = "Floating312" } },
    { Function = BBIf, Params = { Src1Var = "Floating312", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Floats312", SrcValue = 1 } } } },
    { Function = BBGetChampionBySkinName, Params = { Skin = "Morgana", Team = TEAM_UNKNOWN, TeamVar = "Team312", DestVar = "Floating312" } },
    { Function = BBIf, Params = { Src1Var = "Floating312", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSetVarInTable, Params = { DestVar = "Floats312", SrcValue = 1 } } } },
    { Function = BBIf, Params = { Src1Var = "Floats312", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "NeutralMonster_buf_red_offense_big.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}
