-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- The 0.5 s of Rappel's descent on an enemy (see EliseSpiderEInitial for the sources). When she can act again is EliseSpiderEDescent's.
OnBuffDeactivateBuildingBlocks = {
  -- Riot killed the landing indicator (Elise_spider_E_enemy_spiderindicator.troy, which lasts 4.2 s on its own) about when she landed.
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "DescentIndicator", EffectIDVarTable = "CharVars" } },
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
}
