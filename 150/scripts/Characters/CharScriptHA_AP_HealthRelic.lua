-- NOT RETAIL, Reconstruction (3.12, Howling Abyss): the client ships CharScriptHA_AP_HealthRelic with its preload table only (howlingabyssrelicaura). Its
-- blocks are the 1.0.0.132 CharScriptOdinShieldRelic's, the Proving Grounds' relic, with the map's own aura.
CharOnActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetSuppressCallForHelp } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetIgnoreCallForHelp } },
  {
    Function = BBSpellBuffAdd,
    Params = {
      TargetVar = "Owner",
      AttackerVar = "Owner",
      BuffName = "HowlingAbyssRelicAura",
      BuffAddType = BUFF_RENEW_EXISTING,
      StacksExclusive = true,
      BuffType = BUFF_Internal,
      MaxStack = 1,
      NumberOfStacks = 1,
      Duration = 25000,
      BuffVarsTable = "NextBuffVars",
      TickRate = 0,
      CanMitigateDuration = false,
      IsHiddenOnClient = false,
    },
  },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "howlingabyssrelicaura" } },
}
