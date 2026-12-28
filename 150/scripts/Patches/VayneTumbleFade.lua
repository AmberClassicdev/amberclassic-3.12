-- NOT RETAIL. VayneTumbleFade, the stealth of a Tumble during Final Hour, with the patch notes V3.9 change: the stealth ends when a basic attack
-- leaves, not when it hits (3.12 replays: 0.1 to 0.2 seconds after the attack starts, with any distance to the target).
Patches = {
  { Global = "BuffOnLaunchAttackBuildingBlocks", New = true, Value = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
