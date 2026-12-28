-- NOT RETAIL. SwainShadowGrasp (1.0.0.132 script) with Grand Admiral Swain's effects (skin 3, GrandAdmiralSwain, a skin of 1.0.0.133-150).
-- The 1.0.0.150 stub of this script preloads the _grand variant beside each 132 name, one for one; Riot's server sends a skin's variant
-- itself (Shadow Shyvana and Underworld Twisted Fate in the 1.0.0.150/151 replays). No replay shows this skin: the pairing by name is a
-- choice. The skin is Swain's, the buff's caster (Attacker).
-- 3.12: the claws close 0.87 to 0.89 s after they appear (27 casts, replays of 3.11; the buff says 1 s; 0.75 s in the 1.0.0.132 script).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Swain_shadowGrasp_warning_green.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "swain_shadowgrasp_warning_grand_green.troy", EffectNameForOtherTeam = "swain_shadowgrasp_warning_grand_red.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "swain_shadowGrasp_transform.troy" }, Count = 1, Blocks = {
      { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "SkinID150" } },
      { Function = BBIf, Params = { Src1Var = "SkinID150", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { EffectName = "swain_shadowgrasp_transform_grand.troy" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
    } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 0.75 }, Count = 1, Set = { Duration = 1, TickRate = 0.03 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.86, TrackTimeVar = "CloseTime", TrackTimeVarTable = "InstanceVars",
        ExecuteImmediately = false }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
