-- NOT RETAIL: written for Amberline (150/scripts/README.md). A minion or monster hit by Arctic Assault does nothing for half a second. The
-- 3.12 tooltip throws every enemy up and the 3.12 stub names this buff, but the replays show no buff and no movement for these units, so
-- nothing is drawn; time and effect are the shipped 1.0.0.132 script's, and so is the exception for Baron Nashor and the Dragon.
OnBuffActivateBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkin" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkinDragon" }, SubBlocks = {
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
    } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkin" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkinDragon" }, SubBlocks = {
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkin" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ResistantSkinDragon" }, SubBlocks = {
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanCast } },
      { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
    } },
  } },
}
