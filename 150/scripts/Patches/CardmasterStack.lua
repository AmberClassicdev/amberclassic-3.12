-- NOT RETAIL. CardmasterStack (1.0.0.132 script) with Underworld Twisted Fate (skin 7, UnderworldTwistedFate, a skin of 1.0.0.133-150): the 1.0.0.150 stubs preload the _Underworld variants, and
-- Riot's server picks them itself. Replays: 1.0.0.150 14aa14e8 (skin 7, CardmasterStackAttack_tar never sent, UnderworldCardmasterStackAttack_tar
-- on each Stacked Deck hit) and 1.0.0.151 4e14c5d9 (skin 7, the Gate marker after Destiny is GateMarker_red_Underworld, seen from the other team).
-- Patch notes V3.02: a ward does not use up the ready Stacked Deck attack.
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "CardmasterStackAttack_tar.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 7, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "UnderworldCardmasterStackAttack_tar.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBIf", Where = { CompareOp = CO_IS_NOT_TURRET }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Kept312", SrcValue = false } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "CardmasterStackParticle" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Kept312", SrcValue = true } },
    } },
    } },
    { Function = BBIf, Params = { Src1Var = "Kept312", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = "Matched" },
    } },
  } },
}
