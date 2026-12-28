-- NOT RETAIL. Muramana, the toggle of the item (3.12 client text: single target spells and attacks consume 3% of the current mana and deal
-- twice that as physical damage). Riot's 3.12 replays: a buff of 25000 seconds, a cooldown of 1 second, the effects ItemMuramana_Activate
-- and ItemMuramana. Not on damage over time (wiki, 2013).
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "ItemMuramanaToggle.troy"
AutoBuffActivateAttachBoneName = "BUFFBONE_GLB_WEAPON_1"
PersistsThroughDeath = true
NonDispellable = true
SelfExecuteBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "Muramana" }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Muramana", ResetDuration = 0 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "ItemMuramana_Activate.troy", BindObjectVar = "Owner",
        BoneName = "BUFFBONE_GLB_WEAPON_1", TargetObjectVar = "Owner", TargetBoneName = "BUFFBONE_GLB_WEAPON_1", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Muramana",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "Muramana", Src = 1 } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIfPARTypeEquals, Params = { OwnerVar = "Owner", PARType = PAR_MANA }, SubBlocks = {
            { Function = BBGetPAROrHealth, Params = { DestVar = "Mana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "Mana", Src1Value = 0, Src2Value = 0.03, DestVar = "Cost", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Value = 2, DestVar = "Hit", MathOp = MO_MULTIPLY } },
            { Function = BBIf, Params = { Src1Var = "Hit", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
              { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Value = -1, DestVar = "Pay", MathOp = MO_MULTIPLY } },
              { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Pay" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "ItemMuramana.troy", BindObjectVar = "Target",
                  TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                  FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                  Damage = 0, DamageVar = "Hit", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                  SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
            } },
          } },
        } },
      } },
    } },
  } },
}
-- NetherBladeHit (AvatarVars, the table items and champions share): the magic damage of Kassadin's Nether Blade belongs to the attack, which has already been counted (patch notes V3.03).
BuffOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "NetherBladeHit", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIfPARTypeEquals, Params = { OwnerVar = "Owner", PARType = PAR_MANA }, SubBlocks = {
            { Function = BBGetPAROrHealth, Params = { DestVar = "Mana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "Mana", Src1Value = 0, Src2Value = 0.03, DestVar = "Cost", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Value = 2, DestVar = "Hit", MathOp = MO_MULTIPLY } },
            { Function = BBIf, Params = { Src1Var = "Hit", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
              { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Value = -1, DestVar = "Pay", MathOp = MO_MULTIPLY } },
              { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Pay" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "ItemMuramana.troy", BindObjectVar = "Target",
                  TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                  FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                  Damage = 0, DamageVar = "Hit", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                  SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
            } },
          } },
        } },
      } },
    } },
  } },
}
