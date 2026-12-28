-- NOT RETAIL. Disintegrate, Disintegrate (Q) (1.0.0.132 script) with the 1.0.0.138 Pyromania change: "Spells that activate the stun no longer build a charge"
-- (patch notes 1.0.0.138, riftpatchnotes.com). The 132 script reads Pyromania_particle into Count, stuns and removes it when Count >= 1, then
-- always adds a Pyromania charge; the patch adds the charge only when no stun was spent (Count < 1). The charge count (5 -> 4, same notes) is a
-- BbScriptOverrides row on Pyromania.
-- 3.12 effects: the names are those the 3.12 file preloads; annie_q_tar and annie_q_tar_02 on each target, 29 times in the 3.12 replays (Frostfire skin not seen).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Pyromania" },
    Blocks = { { Function = BBIf, Params = { Src1Var = "Count", Value2 = 1, CompareOp = CO_LESS_THAN }, SubBlocks = { { Function = "Matched" } } } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "DisintegrateHit_tar.troy" }, Count = 1, Set = { EffectName = "annie_q_tar.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Disintegrate_hit.troy" }, Count = 1, Set = { EffectName = "annie_q_tar_02.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "DisintegrateHit_tar_frost.troy" }, Count = 1, Set = { EffectName = "annie_skin05_q_tar.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Disintegrate_hit_frost.troy" }, Count = 1, Set = { EffectName = "annie_skin05_q_tar_02.troy" } },
}
