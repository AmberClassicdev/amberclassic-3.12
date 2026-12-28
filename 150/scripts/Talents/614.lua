-- NOT RETAIL. Mastery 614, Tough Skin (3.12). The 3.12 release ships this script without code. Client text, point by point: "Reduces damage
--   taken from monsters by 1 | Reduces damage taken from monsters by 2".
-- Checked on 3.12 replays: 1 and 2 taken off after armor, on the hits of monsters only (never of lane minions).
CharOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "AttackerTeam" } },
    { Function = BBIf, Params = { Src1Var = "AttackerTeam", CompareOp = CO_EQUAL, Value2 = TEAM_NEUTRAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Block", SrcValueByLevel = { 1, 2 } } },
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_SUBTRACT, Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Block", Src2Value = 0 } },
      { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
      } },
    } },
  } },
}
