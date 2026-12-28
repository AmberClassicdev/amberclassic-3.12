-- NOT RETAIL, Reconstruction (3.12, Twisted Treeline): the client ships Spells/TT_RelicAura.luaobj without its blocks (PersistsThroughDeath,
-- Nondispellable, and a preload table: tt_heal_rune.troy, tt_heal_runewell.troy, tt_heal_runecapture.troy, tt_relicheal, tt_speedshrine_buff).
-- The blocks are the 1.0.0.132 OdinShieldRelicAura's, the Proving Grounds' relic, with those effects and the two buffs of the table: the
-- champion who walks on it is healed (TT_RelicHeal) and runs faster (TT_SpeedShrine_Buff, 5 s: LoL wiki, page Ghost Relic, undated).
-- When each effect plays is a guess from its name; the table's test cube and Dragon skin entries are not used.
PersistsThroughDeath = true
Nondispellable = true
BuffName = ""
BuffTextureName = ""
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetForceRenderParticles } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
  {
    Function = BBSpellEffectCreate,
    Params = {
      BindObjectVar = "Owner",
      EffectName = "tt_heal_rune.troy",
      Flags = 0,
      EffectIDVar = "buffParticle",
      EffectIDVarTable = "InstanceVars",
      TargetObjectVar = "Owner",
      SpecificUnitOnlyVar = "Owner",
      SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 0,
      SendIfOnScreenOrDiscard = false,
      PersistsThroughReconnect = true,
      FollowsGroundTilt = false,
      FacesTarget = false,
    },
  },
  {
    Function = BBSpellEffectCreate,
    Params = {
      BindObjectVar = "Owner",
      EffectName = "tt_heal_runewell.troy",
      Flags = 0,
      EffectIDVar = "wellParticle",
      EffectIDVarTable = "InstanceVars",
      TargetObjectVar = "Owner",
      SpecificUnitOnlyVar = "Owner",
      SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 0,
      SendIfOnScreenOrDiscard = false,
      PersistsThroughReconnect = true,
      FollowsGroundTilt = false,
      FacesTarget = false,
    },
  },
  { Function = BBSetVarInTable, Params = { DestVar = "KillMe", DestVarTable = "InstanceVars", SrcValue = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "buffParticle", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "wellParticle", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Owner", EffectName = "tt_heal_runecapture.troy", Flags = 0,
    EffectIDVar = "captureParticle", TargetObjectVar = "Nothing", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN,
    UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 250, SendIfOnScreenOrDiscard = false } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetInvulnerable } },
  {
    Function = BBApplyDamage,
    Params = {
      AttackerVar = "Owner",
      CallForHelpAttackerVar = "Owner",
      TargetVar = "Owner",
      DamageType = TRUE_DAMAGE,
      SourceDamageType = DAMAGESOURCE_INTERNALRAW,
      Damage = 250000,
      PercentOfAttack = 1,
      SpellDamageRatio = 0,
      PhysicalDamageRatio = 0,
      IgnoreDamageIncreaseMods = false,
      IgnoreDamageCrit = false,
    },
  },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
}
BuffOnUpdateStatsBuildingBlocks = {
  {
    Function = BBIf,
    Params = { Src1Var = "KillMe", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL },
    SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TT_RelicAura", ResetDuration = 0 } },
    },
  },
}
BuffOnUpdateActionsBuildingBlocks = {
  {
    Function = BBExecutePeriodically,
    Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastTimeExecuted", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false },
    SubBlocks = {
      {
        Function = BBForNClosestUnitsInTargetArea,
        Params = {
          AttackerVar = "Owner", CenterVar = "Owner", Range = 175, Flags = "AffectHeroes ", IteratorVar = "Unit",
          MaximumUnitsToPick = 1, InclusiveBuffFilter = true,
        },
        SubBlocks = {
          {
            Function = BBIf,
            Params = { Src1Var = "KillMe", Src1VarTable = "InstanceVars", Value2 = false, CompareOp = CO_EQUAL },
            SubBlocks = {
              {
                Function = BBSpellBuffAdd,
                Params = {
                  TargetVar = "Unit",
                  AttackerVar = "Unit",
                  BuffName = "TT_RelicHeal",
                  BuffAddType = BUFF_REPLACE_EXISTING,
                  StacksExclusive = true,
                  BuffType = BUFF_CombatEnchancer,
                  MaxStack = 1,
                  NumberOfStacks = 1,
                  Duration = 30,
                  BuffVarsTable = "NextBuffVars",
                  TickRate = 0,
                  CanMitigateDuration = false,
                  IsHiddenOnClient = false,
                },
              },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Unit", BuffName = "TT_SpeedShrine_Buff",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
                Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              { Function = BBSetVarInTable, Params = { DestVar = "KillMe", DestVarTable = "InstanceVars", SrcValue = true } },
            },
          },
        },
      },
    },
  },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "tt_heal_rune.troy" } },
  { Function = BBPreloadParticle, Params = { Name = "tt_heal_runewell.troy" } },
  { Function = BBPreloadParticle, Params = { Name = "tt_heal_runecapture.troy" } },
  { Function = BBPreloadSpell, Params = { Name = "tt_relicheal" } },
  { Function = BBPreloadSpell, Params = { Name = "tt_speedshrine_buff" } },
}
