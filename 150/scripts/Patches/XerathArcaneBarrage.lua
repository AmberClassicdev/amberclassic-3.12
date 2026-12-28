-- NOT RETAIL. XerathArcaneBarrage (1.0.0.132 script) at 3.12.
-- The ground warning is drawn by the cast itself (XerathArcaneBarrageWrapper), not on the launcher. Skin 3 (IronForgeXerath) has the common one:
-- Riot's server sent Xerath_E_cas_red.troy, never Xerath_DarkIron_E_cas_red.troy, for its 30 barrages in the replays.
-- The damage is Effect1 of XerathArcaneBarrageWrapper, by rank, read from the spell data.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Xerath_E_cas_green.troy" }, Count = 1, Blocks = {} },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "DamageAmount" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "DamageAmount", DestVarTable = "NextBuffVars", Effect = 1, SpellName = "XerathArcaneBarrageWrapper" } } },
}
