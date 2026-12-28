-- NOT RETAIL: written for Amberline (150/scripts/README.md). Sanguine Pool's slow (3.12): the 132 Slow script under the name the client has for it.
BuffTextureName = "Vladimir_SanguinePool.dds"
BuffName = "VladimirSanguinePoolSlow"
AutoBuffActivateEffect = "GLOBAL_SLOW.TROY"
PopupMessage1 = "game_floatingtext_Slowed"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Target", SourceVar = "Attacker" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
}
