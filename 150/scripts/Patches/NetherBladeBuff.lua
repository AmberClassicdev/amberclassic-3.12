-- NOT RETAIL. NetherBladeBuff, Nether Blade (W) (1.0.0.132 script) with the V1.0.0.151 change: "Bonus damage no longer hits inhibitors or the Nexus". The
-- ratio of the same patch is a row of BbScriptOverrides.Line312.cs.
-- Patch notes V3.03: an attack with the active on triggers Muramana once. The damage is a spell's, so NetherBladeHit tells Muramana to leave it out.
-- Of the structures only the turrets take the active's damage (3.12 replays: 104.71 magic on a turret beside the attack).
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "BaseDamage" }, Count = 1,
    Blocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "NetherBladeHit", DestVarTable = "AvatarVars", SrcValue = 1 } },
        { Function = "Matched" },
        { Function = BBSetVarInTable, Params = { DestVar = "NetherBladeHit", DestVarTable = "AvatarVars", SrcValue = 0 } },
      } },
    } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBIf", Where = { CompareOp = CO_IS_NOT_TURRET }, Count = 1, Set = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI } },
}
