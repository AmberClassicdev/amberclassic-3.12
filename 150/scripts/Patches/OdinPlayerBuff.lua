-- NOT RETAIL. Crystal Scar's Aura (1.0.0.132 script), patch notes V1.0.0.153: "Energy champions now receive 2 bonus energy per second". Riot's 3.11
-- replays of that map (three games): Lee Sin and Akali regenerate 12 energy a second, 10 on the other maps. The fury part of the same note is in
-- BattleFury, RenektonPredator and CharScriptShyvana, which give the fury of an attack.
-- "Healing reduction now only affects self-heals and regeneration" (same note). Riot's 3.11 replays of that map, Nidalee's Primal Surge in three
-- games: 0.80 of the spell's heal on herself, 1.00 on an ally. Target is the unit that heals.
Patches = {
  { Global = "BuffOnHealBuildingBlocks", Function = "BBMath", Where = { DestVar = "EffectiveHeal" }, Count = 1, Set = { Src2Var = "HealShare", Src2Value = 0 }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "HealShare", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Target", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "HealShare", SrcValue = 0.8 } },
    } },
  } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIncFlatPARRegenMod, Params = { TargetVar = "Owner", Delta = 2, PARType = PAR_ENERGY } },
  } },
}
