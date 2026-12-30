-- NOT RETAIL. CharScriptGraves (1.0.0.132 script): a hit dealt or taken renews True Grit for 3 s, not 4. V1.0.0.128 took the buff from 4 to
-- 3 seconds, and the recorded 3.11 matches renew it for 3.00 every time (GravesPassiveGrit, 14 508 renewals).
Patches = {
  { Global = "CharOnPreDealDamageBuildingBlocks", Function = "BBSpellBuffRenew", Where = { BuffName = "GravesPassiveGrit" }, Count = 1, Set = { ResetDuration = 3 } },
  { Global = "CharOnPreDamageBuildingBlocks", Function = "BBSpellBuffRenew", Where = { BuffName = "GravesPassiveGrit" }, Count = 1, Set = { ResetDuration = 3 } },
}
