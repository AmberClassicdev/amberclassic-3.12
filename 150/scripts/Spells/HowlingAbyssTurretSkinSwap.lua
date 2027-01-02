-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships HowlingAbyssTurretSkinSwap with its preload table only (the ha_ap_orderturret and
-- ha_ap_chaosturret models), HowlingAbyssTurretAnimDelay empty. Riot's 3.11 ARAM replays (the 14 turrets of three matches that lost a stage): every lane
-- turret takes skin 1 of its side's HA_AP_OrderTurret / HA_AP_ChaosTurret at 0.3 s. Below 66% health (0.664 held 2.2 s without a change; the change comes
-- with the next value under it) it takes skin 0 back and plays Break1, and skin 2 follows 4.9 s later; below 33% skin 0, Break2, and skin 3 after 4.7 s.
-- Its death plays Break3 on skin 0, with the flag that keeps the ruins (Riot312Bit8): without it the client
-- stood the turret up again. No ARAM replay of 3.12 is at hand.
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSetVarInTable, Params = { DestVar = "TurretModel", DestVarTable = "CharVars", SrcValue = "HA_AP_ChaosTurret" } },
  { Function = BBIf, Params = { Src1Var = "TeamID", Value2 = TEAM_ORDER, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "TurretModel", DestVarTable = "CharVars", SrcValue = "HA_AP_OrderTurret" } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "TurretStage", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 1, OverrideSpells = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "HealthPercent", OwnerVar = "Owner", Function = GetHealthPercent, PARType = PAR_MANA } },
  { Function = BBIf, Params = { Src1Var = "HealthPercent", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HealthPercent", Value2 = 0.33, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "TurretStage", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "TurretStage", DestVarTable = "CharVars", SrcValue = 2 } },
        { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 0, OverrideSpells = false } },
        { Function = BBPlayAnimation, Params = { AnimationName = "Break2", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HowlingAbyssTurretAnimDelay", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 4.7, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
      } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "HealthPercent", Value2 = 0.66, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "TurretStage", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "TurretStage", DestVarTable = "CharVars", SrcValue = 1 } },
        { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 0, OverrideSpells = false } },
        { Function = BBPlayAnimation, Params = { AnimationName = "Break1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HowlingAbyssTurretAnimDelay", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 4.9, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
      } },
    } },
  } },
}
BuffOnDeathBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "TurretStage", DestVarTable = "CharVars", SrcValue = 3 } },
  { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 0, OverrideSpells = false } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Break3", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = true, Riot312Bit8 = true } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadCharacter, Params = { Name = "ha_ap_orderturret" } },
  { Function = BBPreloadCharacter, Params = { Name = "ha_ap_chaosturret" } },
  { Function = BBPreloadSpell, Params = { Name = "howlingabyssturretanimdelay" } },
}
