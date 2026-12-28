-- NOT RETAIL. Incinerate, Incinerate (W) (1.0.0.132 script) with the 1.0.0.138 Pyromania change: "Spells that activate the stun no longer build a charge"
-- (patch notes 1.0.0.138, riftpatchnotes.com). The 132 script reads Pyromania_particle into Count, stuns and removes it when Count >= 1, then
-- always adds a Pyromania charge; the patch adds the charge only when no stun was spent (Count < 1). The charge count (5 -> 4, same notes) is a
-- BbScriptOverrides row on Pyromania.
-- 3.12 effects: the names are those the 3.12 file preloads; annie_w_buf on each target, 95 times in the 3.12 replays (Frostfire skin not seen).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Pyromania" },
    Blocks = { { Function = BBIf, Params = { Src1Var = "Count", Value2 = 1, CompareOp = CO_LESS_THAN }, SubBlocks = { { Function = "Matched" } } } } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Incinerate_buf.troy" }, Count = 1, Set = { EffectName = "annie_w_buf.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Incinerate_buf_frost.troy" }, Count = 1, Set = { EffectName = "annie_skin05_w_buf.troy" } },
}
