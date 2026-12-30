-- NOT RETAIL. 3.12.0.258 (the 1.0.0.132 script runs; the 3.12 client ships no code): the health relic of the Howling Abyss and of the Crystal Scar
-- restores 81 + 13 a level in health and in mana (1.0.0.132: 81 + 9 a level, and 60% of it in mana), and 20 energy as before. Riot's 3.11 replays, the
-- stat blocks around each pick-up, the common amount of every level from 4 to 18: Crystal Scar (five matches) 146 health and 146 mana at level 5, 315
-- health at level 18; Howling Abyss (three matches) the same mana and 80% of the health (116.8, 252), which is that map's aura (healing reduced by
-- 20%, HowlingAbyssAura). No ARAM or Dominion replay of 3.12 is at hand; the V3.12 notes name no change of the relics.
-- Patch notes V1.0.0.153: the relics "now grant Fury", 10 to Tryndamere, 20 to Renekton and 6 to Shyvana (once she has learned Dragon's Descent, as for
-- her attacks); each is known here by the buff of his passive.
-- Both effects are on the bone C_BUFFBONE_GLB_CENTER_LOC (261 of 261 in the 3.11 replays), not on the root.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Odin_HealthPackHeal.troy" }, Count = 1, Set = { BoneName = "C_BUFFBONE_GLB_CENTER_LOC" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Summoner_Mana.troy" }, Count = 1, Set = { BoneName = "C_BUFFBONE_GLB_CENTER_LOC" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "HealAmount" }, Set = { SrcValueByLevel = {
    94, 107, 120, 133, 146, 159, 172, 185, 198, 211, 224, 237, 250, 263, 276, 289, 302, 315 } } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "ManaAmount" }, Set = { Src2Value = 1 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 20 }, Count = 1, Before = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "BattleFury" }, SubBlocks = {
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 10, PARType = PAR_OTHER } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "RenektonPredator" }, SubBlocks = {
      { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 20, PARType = PAR_OTHER } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ShyvanaPassive" }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "UltimateRank", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBIf, Params = { Src1Var = "UltimateRank", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 6, PARType = PAR_OTHER } },
      } },
    } },
  } },
}
