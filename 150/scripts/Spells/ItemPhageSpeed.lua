-- NOT RETAIL. ItemPhageSpeed, the movement speed of Phage, Trinity Force and Entropy after a kill (3.12). Riot's 3.12 replays: 2 seconds;
-- the one of the kill takes the other away.
AutoBuffActivateEffect = "Boots_Deathmarch.troy"
AutoBuffActivateEffect2 = "Global_Haste.troy"
AutoBuffActivateAttachBoneName2 = "L_BUFFBONE_GLB_FOOT_LOC"
AutoBuffActivateEffect3 = "Global_Haste.troy"
AutoBuffActivateAttachBoneName3 = "R_BUFFBONE_GLB_FOOT_LOC"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
      DeltaVarTable = "InstanceVars" } },
}
