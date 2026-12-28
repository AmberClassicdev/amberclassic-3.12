-- NOT RETAIL. CharScriptAkali (1.0.0.132 script): Shadow Dance (R) gains a charge every Effect3 seconds of the 3.12 spell data, by rank.
-- The tooltip's next-rank value is 7.5 s lower, not 5 (3.12 replays: 28.8 / 21.6, 21.6 / 14.4 with 4 % cooldown reduction).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBMath", Where = { DestVar = "DanceTimerCooldownNL", MathOp = MO_SUBTRACT }, Count = 1, Set = { Src2Value = 7.5 } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "DanceTimerCooldown" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "DanceTimerCooldown", Effect = 3, SpellName = "AkaliShadowDance", LevelVar = "Level" } } },
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 25 }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "First312", Effect = 3, SpellName = "AkaliShadowDance", LevelVar = "Level" } } },
    Set = { Duration = 0, DurationVar = "First312" } },
}
