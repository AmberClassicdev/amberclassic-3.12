-- NOT RETAIL. CaitlynHeadshot (1.0.0.132 script: the ready Headshot) with the V3.02 change: "Headshot is no longer consumed when attacking
-- wards". A ward (the SharedWardBuff marker every ward carries) is struck by the plain attack, as a turret already is.
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBOverrideAutoAttack", Count = 1, Blocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Nothing", BuffName = "SharedWardBuff" },
        SubBlocks = { { Function = "Matched" } } },
    } },
}
