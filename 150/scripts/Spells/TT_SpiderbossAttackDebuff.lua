-- NOT RETAIL. Corrosion, Vilemaw's stacking debuff (1.0.0.150, the new Twisted Treeline; tooltip game_buff_tooltip_TTSpiderbossAttackDebuff:
-- "[client text]"). "A stacking debuff that reduces your armor and
-- magic resistance by 0.5 (estimate). The debuff caps at 60 stacks. Being hit by its melee basic attacks will apply one stack, while his
-- long ranged attacks apply 4 stacks and his short ranged AoE slam attacks will apply 15 stacks" (LoL wiki, page Vilemaw, revision of
-- 29 October 2012, still so on 8 November 2012). The stacks are added by Vilemaw's spells: Vile Sting (TT_SpiderbossAttack2, 3) one, Webbing
-- (TT_SpiderbossAttack) four, the Smash's slam (TT_SpiderbossSmashCaster) fifteen.
-- Every stack is a buff of its own and runs these blocks: each takes its own 0.5 (60 stacks: 30). Taking the count's total in each stack
-- took 1800 at 60 stacks (seen in game, 27 December 2026).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = -0.5 } },
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = -0.5 } },
}
