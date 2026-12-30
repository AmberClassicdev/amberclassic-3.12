-- NOT RETAIL. Bear Stance's speed in 3.12 (patch notes V3.5 and V3.6, 3.12 tooltip): 15 to 35%, no unit collision, and a small dash at a champion the attack will stun.
-- 3.12 replay, 12 dashes: sent with the attack's start, at 1.5 times his movement speed, about 100 units short of the target (91 to 118),
-- keeping his facing (all 84 dashes of the 3.11 to 3.13 replays).
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): its own activation replaces BearStance,
-- _max at rank 5 (3.11: 122 in two games, all after the last plain one).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MoveSpeedMod" }, Count = 1, Set = { SrcValueByLevel = { 0.15, 0.2, 0.25, 0.3, 0.35 } } },
  { Global = "OnBuffActivateBuildingBlocks", Append = { { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } } } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = { { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } } } },
  { Global = "BuffOnPreAttackBuildingBlocks", New = true, Value = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "UdyrBearStance" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "UdyrBearStunCheck" }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "DashSpeed" } },
      { Function = BBMath, Params = { Src1Var = "DashSpeed", Src1Value = 0, Src2Value = 1.5, DestVar = "DashSpeed", MathOp = MO_MULTIPLY } },
      { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Target", Speed = 0, SpeedVar = "DashSpeed", Gravity = 0, MoveBackBy = 100, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = POSTPONE_CURRENT_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING, IdealDistance = 0 } },
    } },
    } },
    } },
  } },
  { Global = "AutoBuffActivateEffect", Value = "" },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBGetSlotSpellInfo, Params = { DestVar = "SpiritLevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } }, { Function = BBIf, Params = { Src1Var = "SpiritLevel", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_bear_activation_max.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } }, { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_bear_activation.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "BearStance.troy", Flags = 0, EffectIDVar = "Stance312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Stance312", EffectIDVarTable = "InstanceVars" } },
  } },
}
