-- NOT RETAIL: written for Amberline (150/scripts/README.md). Surging Tides' icon; its tooltip shows the 40 movement speed NamiPassiveDebuff
-- gives (Riot sends 40 at every level).
PersistsThroughDeath = true
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetBuffToolTipVar, Params = { Value = 40, Index = 1 } },
}
