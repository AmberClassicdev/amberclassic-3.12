-- NOT RETAIL. UdyrTurtleAttack (1.0.0.132 script) with the V3.5 change to Turtle Stance: "No longer returns mana when dealing damage".
-- 3.12 effects: the file preloads none of the two effects of the 132 script any more.
-- 3.11 (668acfbe): the share of the damage given back is the stance's life steal (UdyrTurtleStance), not a drain of the attack.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "GlobalDrainMana" }, Count = 1, Blocks = {
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "ManaDrainPercent" }, Count = 1,
    Set = { Src1Value = 0 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "ItemLifesteal.troy" }, Count = 1, Blocks = {
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "globalhit_physical.troy" }, Count = 1, Blocks = {
  } },
}
