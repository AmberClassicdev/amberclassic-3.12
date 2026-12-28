-- NOT RETAIL, Reconstruction (3.12, Howling Abyss): the client ships CharScriptHA_AP_ChaosTurret3 with its preload table only (aramturretbonus,
-- turretbonushealth, turretchampiondelta, turretassistmanager, turretdamagemanager, turretglowparticle, howlingabyssturretskinswap). The Howling Abyss
-- replaced the Proving Grounds (patch V3.6), so the blocks are the ones of CharScriptARAMChaosTurretNexus in this folder, the tower with the same id in the
-- map's CreateLevelProps. ARAMTurretBonus and HowlingAbyssTurretSkinSwap (this folder's
-- Spells) are read from Riot's 3.11 ARAM replays, and so is the rest of the set on this tower: the same 1250 health and 150 armor and magic resist
-- as the others (the Proving Grounds' nexus towers had none). TurretGlowParticle is the one of the Rift (Spells/TurretGlowParticle.lua).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentArmorPenetrationMod, TargetVar = "Owner", Delta = 0.3 } },
}
CharOnActivateBuildingBlocks = {
  {
    Function = BBSetVarInTable,
    Params = { DestVar = "BonusHealth", DestVarTable = "NextBuffVars", SrcValue = 250 },
  },
  {
    Function = BBSetVarInTable,
    Params = { DestVar = "BubbleSize", DestVarTable = "NextBuffVars", SrcValue = 800 },
  },
  {
    Function = BBSpellBuffAdd,
    Params = {
      TargetVar = "Owner",
      AttackerVar = "Owner",
      BuffName = "TurretBonusHealth",
      BuffAddType = BUFF_REPLACE_EXISTING,
      StacksExclusive = true,
      BuffType = BUFF_Internal,
      MaxStack = 1,
      NumberOfStacks = 1,
      Duration = 1,
      BuffVarsTable = "NextBuffVars",
      TickRate = 0,
      CanMitigateDuration = false,
      IsHiddenOnClient = false,
    },
  },
  {
    Function = BBSpellBuffAdd,
    Params = {
      TargetVar = "Owner",
      AttackerVar = "Owner",
      BuffName = "TurretChampionDelta",
      BuffAddType = BUFF_REPLACE_EXISTING,
      StacksExclusive = true,
      BuffType = BUFF_Internal,
      MaxStack = 1,
      NumberOfStacks = 1,
      Duration = 25000,
      BuffVarsTable = "NextBuffVars",
      TickRate = 10,
      CanMitigateDuration = false,
      IsHiddenOnClient = false,
    },
  },
  {
    Function = BBSpellBuffAdd,
    Params = {
      TargetVar = "Owner",
      AttackerVar = "Owner",
      BuffName = "TurretAssistManager",
      BuffAddType = BUFF_RENEW_EXISTING,
      StacksExclusive = true,
      BuffType = BUFF_Internal,
      MaxStack = 1,
      NumberOfStacks = 1,
      Duration = 25000,
      BuffVarsTable = "NextBuffVars",
      TickRate = 1,
      CanMitigateDuration = false,
      IsHiddenOnClient = false,
    },
  },
  {
    Function = BBSpellBuffAdd,
    Params = {
      TargetVar = "Owner",
      AttackerVar = "Owner",
      BuffName = "TurretDamageManager",
      BuffAddType = BUFF_RENEW_EXISTING,
      StacksExclusive = true,
      BuffType = BUFF_Internal,
      MaxStack = 1,
      NumberOfStacks = 1,
      Duration = 25000,
      BuffVarsTable = "NextBuffVars",
      TickRate = 1,
      CanMitigateDuration = false,
      IsHiddenOnClient = false,
    },
  },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TurretGlowParticle", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ARAMTurretBonus", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 480, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HowlingAbyssTurretSkinSwap", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  { Function = BBSetDodgePiercing, Params = { TargetVar = "Owner", Value = true } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "aramturretbonus" } },
  { Function = BBPreloadSpell, Params = { Name = "turretbonushealth" } },
  { Function = BBPreloadSpell, Params = { Name = "turretchampiondelta" } },
  { Function = BBPreloadSpell, Params = { Name = "turretassistmanager" } },
  { Function = BBPreloadSpell, Params = { Name = "turretdamagemanager" } },
  { Function = BBPreloadSpell, Params = { Name = "turretglowparticle" } },
  { Function = BBPreloadSpell, Params = { Name = "howlingabyssturretskinswap" } },
}
