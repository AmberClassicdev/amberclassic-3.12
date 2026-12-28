-- NOT RETAIL. ShyvanaFireballMissile (1.0.0.132 script) with Shadow Shyvana's effects (skin 3, ShadowShyvana, a skin of 1.0.0.133-150).
-- The 1.0.0.150 stubs preload the _shadow variants beside the 132 names, and Riot's server picks them itself: in a 1.0.0.151 replay
-- (8e4cbf6b, CreateHero skin 3; 1.0.0.151 changed nothing of Shyvana) every effect of her kit goes out as its _Shadow variant, the plain names
-- never. The skin is read from the unit the 132 script takes the effect's team from (BBGetTeamID into TeamID).
-- Patch notes V3.9 and the 3.12 tooltip, Flame Breath: 80/115/150/185/220 damage (80 to 260 before), through every unit it hits, no armor reduction, a
-- 5 s debuff (4 before) under which her attacks deal 2% of the target's maximum health. 3.12 replay: buff type 3, 5 s, several units for one shot.
-- 3.12: Ice Drake Shyvana (skin 4) has her own burst, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "BuffOnBeingHitBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "shyvana_flameBreath_reignite.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Caster", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "shyvana_flameBreath_reignite_shadow.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "shyvana_flameBreath_dragon_burn.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "shyvana_flameBreath_dragon_burn_Shadow.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "shyvana_flameBreath_tar_02.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "shyvana_flameBreath_tar_Shadow.troy" } },
      } },
      { Function = BBElseIf, Params = { Src1Var = "SkinID150", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "shyvana_frostshyvana_flamebreath_tar_02.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "shyvana_flameBreath_indicator.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "shyvana_flameBreath_indicator_Shadow.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  -- Riot's BuffAdd2 of ShyvanaFireballMissile (the armor reduction of Flame Breath) carries BUFF_Shred, 27 (150/151 replays, 231 adds).
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissile" }, Count = 3,
    Set = { BuffType = BUFF_Shred } },
  { Global = "BuffOnBeingHitBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ProcDamage" }, Count = 1, Blocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "TargetMaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "TargetMaxHealth", Src1Value = 0, Src2Value = 0.02, DestVar = "ProcDamage", MathOp = MO_MULTIPLY } },
  } },
  { Global = "BuffOnBeingHitBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "ProcDamage" }, Count = 1, Set = { SpellDamageRatio = 0 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = IncPercentArmorMod }, Count = 1, Blocks = {
    } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "SpellBaseDamage" }, Count = 1, Set = { SrcValueByLevel = { 80, 115, 150, 185, 220 } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBDestroyMissile", Count = 3, Blocks = {
    } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaFireballMissile" }, Count = 3, Set = { Duration = 5, BuffType = BUFF_CombatDehancer } },
}
