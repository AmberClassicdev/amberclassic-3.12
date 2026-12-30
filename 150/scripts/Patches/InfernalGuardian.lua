-- NOT RETAIL. InfernalGuardian, Summon Tibbers (R) (1.0.0.132 script) with the 1.0.0.138 Pyromania change: "Spells that activate the stun no longer build a charge"
-- (patch notes 1.0.0.138, riftpatchnotes.com). The 132 script reads Pyromania_particle into Count, stuns and removes it when Count >= 1, then
-- always adds a Pyromania charge; the patch adds the charge only when no stun was spent (Count < 1). The charge count (5 -> 4, same notes) is a
-- BbScriptOverrides row on Pyromania.
-- 3.12: Tibbers's maximum health is Effect2, by rank. His record holds the health of rank 1, so the bonus is what the rank adds.
-- 3.12 effects: the names are those the 3.12 file preloads; annie_r_cas at the point, Annie as its target, in the 3.12 replays (the variants of skins 2, 5 and 9 not seen).
-- 3.11 to 3.13 replays: half a second before the first order to Tibbers.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { Src = 0.5, SlotNumber = 3, SlotType = SpellSlots, SpellbookType = SPELLBOOK_CHAMPION, OwnerVar = "Owner", BroadcastEvent = false } },
  } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Pyromania" },
    Blocks = { { Function = BBIf, Params = { Src1Var = "Count", Value2 = 1, CompareOp = CO_LESS_THAN }, SubBlocks = { { Function = "Matched" } } } } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpawnPet", Where = { Skin = "AnnieTibbers" }, Count = 1,
    Before = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Health312", Effect = 2, SpellName = "InfernalGuardian" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "HealthRank1", Effect = 2, SpellName = "InfernalGuardian", Level = 1 } },
      { Function = BBMath, Params = { Src1Var = "Health312", Src2Var = "HealthRank1", Src1Value = 0, Src2Value = 0, DestVar = "HealthBonus312", MathOp = MO_SUBTRACT } },
    },
    Remove = { "HealthBonusByLevel" }, Set = { HealthBonusVar = "HealthBonus312" } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "HealthAmount" }, Count = 1,
    Block = { Function = BBSetVarInTable, Params = { DestVar = "HealthAmount", DestVarTable = "NextBuffVars", SrcVar = "HealthBonus312" } } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "InfernalGuardian_tar.troy" }, Count = 2, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_skin02_r_cas.troy", TargetObjectVar = "Owner" } } } },
    { Function = BBElseIf, Params = { Src1Var = "Skin312", Value2 = 9, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_skin09_r_cas.troy", TargetObjectVar = "Owner" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_r_cas.troy", TargetObjectVar = "Owner" } } } },
  } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "infernalguardian_tar_frost.troy" }, Count = 2, Blocks = {
    { Function = "Matched", Set = { EffectName = "annie_skin05_r_cas.troy", TargetObjectVar = "Owner" } },
  } },
}
