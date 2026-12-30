-- NOT RETAIL. WormAttack (1.0.0.132 script: Baron Nashor's attack, Voracious Corrosion) with the 1.0.0.134 change (patch notes V1.0.0.134,
-- General): "Baron Nashor can no longer critically strike, but his base damage has been increased 10% to compensate" and "Updated Baron
-- Nashor's character stats so that his attack damage reflects how much damage he actually deals". The 132 hit is 0.7 of the record's base
-- attack damage (600 x 0.7 = 420, BaseCritChance 10); the 1.0.0.150 record (DATA/Characters/Worm/Worm.inibin) has BaseDamage 460 and
-- BaseCritChance 0, i.e. 420 x 1.1 = 462 written as the damage he deals (the 2012 wiki infobox: damage 460, critical 0%). Reconstruction:
-- the 150 script is not shipped; the hit takes the whole record's attack damage (PercentOfAttack 1 instead of 0.7), so it deals the 460
-- the record states.
-- 3.12: Voracious Corrosion no longer takes 50% of the target's attack damage; the physical and magic damage it deals to Baron Nashor is halved
-- (V3.10 notes; client text game_buff_tooltip_WormAttack: "[client text]"). 3.12 replays, games with
-- a Baron fight: the attack damage sent does not move, every physical or magic hit on him is exactly half until the buff ends, true damage is whole.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "BaseDamage", PercentOfAttack = 0.7 },
    Set = { PercentOfAttack = 1 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "DamageMod", Src2Value = -0.5 }, Set = { Src2Value = 0 } },
  { Global = "BuffOnPreDealDamageBuildingBlocks", New = true, Append = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Worm", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src2Value = 0.5, DestVar = "DamageAmount", MathOp = MO_MULTIPLY } },
      } },
    } },
  } },
}
