-- Trundle, Pillar of Ice: the push of an enemy the pillar rises under (see Patches/TrundleCircle.lua). NOT RETAIL: written for Amberline.
-- The 3.12 file has the flags and the name of GlobalWallPush, and Riot's 3.11 server moved both the same way: the movement is that script's.
NotSingleTargetSpell = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
CastingBreaksStealth = false
IsDamagingSpell = false
BuffName = "CrystalizePush"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "TargetPos", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "TargetPos", Speed = 600, Gravity = 0, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE,
      MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING, IdealDistance = 0 } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
