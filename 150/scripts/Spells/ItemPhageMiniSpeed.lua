-- NOT RETAIL. ItemPhageMiniSpeed, the movement speed of Phage, Trinity Force and Entropy after an attack (3.12). Riot's 3.12 replays: 2
-- seconds; the one of the kill takes the other away.
AutoBuffActivateEffect = "Boots_Deathmarch.troy"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ItemPhageSpeed" }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ItemPhageSpeed" }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
        DeltaVarTable = "InstanceVars" } },
  } },
}
