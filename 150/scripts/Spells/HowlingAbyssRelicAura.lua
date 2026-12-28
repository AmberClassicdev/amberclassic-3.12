-- NOT RETAIL, Reconstruction (3.12, Howling Abyss): the client ships Spells/HowlingAbyssRelicAura.luaobj without its blocks (PersistsThroughDeath,
-- Nondispellable, and a preload table: ha_ap_healingbuff.troy and odinshieldrelicbuffheal). The blocks are the 1.0.0.132 OdinShieldRelicAura's, the
-- Proving Grounds' relic, with this map's particle. The heal stays the shared OdinShieldRelicBuffHeal, which the table names; its measured
-- amounts are in Patches/OdinShieldRelicBuffHeal.lua. Riot's 3.11 ARAM replays: four relics at 3:10, each back 40 s after its pick-up.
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
      EffectName = "ha_ap_healingbuff.troy",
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
  { Function = BBSetVarInTable, Params = { DestVar = "KillMe", DestVarTable = "InstanceVars", SrcValue = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "buffParticle", EffectIDVarTable = "InstanceVars" } },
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
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HowlingAbyssRelicAura", ResetDuration = 0 } },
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
                  BuffName = "OdinShieldRelicBuffHeal",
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
              { Function = BBSetVarInTable, Params = { DestVar = "KillMe", DestVarTable = "InstanceVars", SrcValue = true } },
            },
          },
        },
      },
    },
  },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "ha_ap_healingbuff.troy" } },
  { Function = BBPreloadSpell, Params = { Name = "odinshieldrelicbuffheal" } },
}
