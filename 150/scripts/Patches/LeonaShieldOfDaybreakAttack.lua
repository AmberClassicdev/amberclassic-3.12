-- NOT RETAIL. LeonaShieldOfDaybreakAttack, Shield of Daybreak (Q) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The stun lasts Effect1 seconds; the 132 script writes 1.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyStun", Where = { Duration = 1 }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Stun312", Effect = 1, SpellName = "LeonaShieldOfDaybreak" } } },
    Set = { Duration = 0, DurationVar = "Stun312" } },
}
