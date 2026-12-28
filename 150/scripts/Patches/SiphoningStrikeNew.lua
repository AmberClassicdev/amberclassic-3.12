-- NOT RETAIL. The charged attack is SiphoningStrikeAttack (extra slot 0; 3.12 replays, 365 of 365).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBOverrideAutoAttack, Params = { SpellSlot = 0, SlotType = ExtraSlots, OwnerVar = "Owner", AutoAttackSpellLevel = 1, CancelAttack = false } },
  } },
  -- The beam leaves with the buff however it ends (3.11 and 3.12 replays: 462 of 463); the 1.0.0.132 script removed it on a hit only.
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "ParticleID", EffectIDVarTable = "InstanceVars" } },
    { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
  } },
}
