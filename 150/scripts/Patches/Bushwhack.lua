-- NOT RETAIL. Bushwhack (1.0.0.132 script, Nidalee's W): the trap lives Effect4 minutes and its two marks last Effect3 seconds of the 3.12 spell data
-- (4 and 12; 2 and 6 on The Crystal Scar and the Twisted Treeline, MapValues312.cs).
-- 3.12: the damage mark lasts 2.5 s (143 adds); the sight keeps the seconds of the trap's Effect3 (BushwhackDamage).
-- 3.12: a sprung trap shows trigger_01 alone (152 of 152 in the replays, on four skins; the 3.12 file preloads no other): it has the sound trigger_02 had.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "nidalee_bushwhack_trigger_02.troy" }, Count = 1, Blocks = {} },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 12 }, Count = 2, Before = {
    { Function = BBGetSpellEffect, Params = { DestVar = "MarkTime312", Effect = 3, SpellName = "Bushwhack" } },
  }, Set = { Duration = 0, DurationVar = "MarkTime312" } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 240 }, Count = 1, Before = {
    { Function = BBGetSpellEffect, Params = { DestVar = "TrapMinutes312", Effect = 4 } },
    { Function = BBMath, Params = { Src1Var = "TrapMinutes312", Src1Value = 0, Src2Value = 60, DestVar = "TrapSeconds312", MathOp = MO_MULTIPLY } },
  }, Set = { Duration = 0, DurationVar = "TrapSeconds312" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "BushwhackDamage" }, Count = 1, Remove = { "DurationVar" }, Set = { Duration = 2.5 } },
}
