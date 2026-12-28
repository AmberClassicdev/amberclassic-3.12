-- NOT RETAIL: written for Amberline (150/scripts/README.md). Thrown up by the first of Let's Bounce!'s slams that reaches the unit, 1 s.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetStunned } },
}
