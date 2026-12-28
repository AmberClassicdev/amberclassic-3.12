-- NOT RETAIL. RenektonSliceAndDice (1.0.0.132 script): a minion or monster out of Renekton's sight was neither struck nor counted for the second dash.
-- Patch notes V3.02: "Fixed a bug where they wouldn't work on minion that he couldn't see."
-- The armor debuff is a BUFF_Shred (27; 3.12 replays, 45 of 45), as the 1.0.0.132 script
-- already has it in one of its four hooks.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "BuffOnCollisionBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ShouldHit", SrcValue = false }, Count = 1, Set = { SrcValue = true } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ShouldHit", SrcValue = false }, Count = 1, Set = { SrcValue = true } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ShouldHit", SrcValue = false }, Count = 1, Set = { SrcValue = true } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ShouldHit", SrcValue = false }, Count = 1, Set = { SrcValue = true } },
}
