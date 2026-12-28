-- NOT RETAIL. CharScriptCaitlyn (1.0.0.132 script) with the V3.7 change to Headshot: "No longer gains stacks when attacking structures".
-- 3.12: a Headshot readied by a shot from the brush lasts 1 s, as its shot follows at once (64 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "CharOnHitUnitBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "CaitlynHeadshotCount" }, Count = 2,
    Blocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = { { Function = "Matched" } } },
      } },
    } },
  { Global = "CharOnPreAttackBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "CaitlynHeadshot" }, Count = 1, Set = { Duration = 1 } },
}
