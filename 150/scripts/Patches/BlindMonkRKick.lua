-- NOT RETAIL. BlindMonkRKick (1.0.0.132 script, which still runs on 1.0.0.150) with the gameplay globals of the 1.0.0.150 release's own stub of
-- this script: IsDeathRecapSource = true. The stub ships no code, but it does set these, and the 1.0.0.132 script does not.
-- The type of BlindMonkRKick in the 3.12 replays is Knockback (31 adds measured).
-- The buff lasts 1 second (3.12 replays, 31 of 31).
Patches = {
  { Global = "IsDeathRecapSource", Value = true, New = true },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Knockback }, Count = 1, Set = { Duration = 1 } },
}
