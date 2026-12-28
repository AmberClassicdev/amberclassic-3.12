-- NOT RETAIL. NocturneParanoiaDash (1.0.0.132 script) with the effects of Eternum Nocturne (skin 5, mesh Nocturne_cyber_templar).
-- 3.12: the stub of the spell preloads the skin's own effect beside the base one, which it replaces for that skin, as Riot's server does for the skins seen
-- in the replays. Read from the 3.12 client (names of the effects and of the skin's mesh); this skin is in no replay.
-- 3.12 replays (12 of 12): the dash plays Spell4 and stops it at its end; the run is not overridden.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBOverrideAnimation", Where = { OverrideAnim = "Spell4" }, Count = 1, Blocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell4", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBClearOverrideAnimation", Where = { ToOverrideAnim = "Run" }, Count = 1, Blocks = {
    { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Spell4", Blend = true } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneParanoiaDash_tar.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_paranoiadash_tar.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneParanoiaDash_tar.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_paranoiadash_tar.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}
