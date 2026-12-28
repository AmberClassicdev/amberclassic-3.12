-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- The second of a spiderling's way out (Aura, 1 s, see EliseSpiderlingFadeOut): at its end Riot's server sent the fade (1.5 s, 1.0) and
-- the spiderling's death, and took EliseSpiderling off Elise (EliseSpiderlingStats does both as it goes).
-- 3.12: out of reach, invulnerable and unable to act for that second (see EliseSpiderlingFadeOut).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { Status = SetTargetable, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetInvulnerable, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Elise" } },
  { Function = BBPushCharacterFade, Params = { TargetVar = "Owner", FadeAmount = 1, fadeTime = 1.5, IDVar = "ID", IDVarTable = "InstanceVars" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Elise", BuffName = "EliseSpiderlingStats", ResetDuration = 0 } },
}
