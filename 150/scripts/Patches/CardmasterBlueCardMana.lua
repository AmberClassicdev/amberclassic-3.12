-- NOT RETAIL. CardmasterBlueCardMana (1.0.0.132 script: the mana Twisted Fate's Blue Card gives back) with the restore effect of 1.0.0.150: Riot's
-- server draws AthenesUnholyGrail_ManaRestore_tar.troy on Twisted Fate and on the unit hit, each effect bound to and aimed at the same unit, on 172
-- of 173 blue cards from 1.0.0.150 to 154; soraka_infuse_ally_tar.troy, the 132 effect, was still there in 1.0.0.146 (28 of 28). The 150 stubs
-- preload both names.
-- 3.12: the card gives a set amount of mana (patch notes V3.7), Effect6 of PickACard by rank; the 132 script gives 65% of the damage.
Patches = {
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "soraka_infuse_ally_tar.troy", BindObjectVar = "Attacker" }, Count = 1,
    Set = { EffectName = "AthenesUnholyGrail_ManaRestore_tar.troy" } },
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "soraka_infuse_ally_tar.troy", BindObjectVar = "Caster" }, Count = 1,
    Set = { EffectName = "AthenesUnholyGrail_ManaRestore_tar.troy", TargetObjectVar = "Caster" } },
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBMath", Where = { DestVar = "manaRestore" }, Count = 1,
    Blocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "PickLevel312", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "manaRestore", Effect = 6, SpellName = "PickACard", LevelVar = "PickLevel312" } },
    } },
}
