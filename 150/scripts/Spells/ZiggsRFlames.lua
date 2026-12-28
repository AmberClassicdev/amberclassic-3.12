-- Ziggs, Mega Inferno Bomb: the flames over the landing zone, taken away at the end of this buff (see ZiggsR.lua). NOT RETAIL: written for Amberline.
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Flames1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Flames2", EffectIDVarTable = "InstanceVars" } },
}
