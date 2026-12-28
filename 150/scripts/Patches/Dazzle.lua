-- NOT RETAIL. Dazzle (E) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The stun lasts Effect2 seconds, by rank (patch notes V3.04: 1.2 / 1.3 / 1.4 / 1.5 / 1.6, from 1.5).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyStun", Where = { Duration = 1.5 }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Stun312", Effect = 2, SpellName = "Dazzle" } } },
    Set = { Duration = 0, DurationVar = "Stun312" } },
}
