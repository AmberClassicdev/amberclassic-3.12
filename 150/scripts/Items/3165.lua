-- NOT RETAIL. Morellonomicon (3.12). Client text of 3.12: "+20% Cooldown Reduction" (not unique), "[client text]" Any magic damage does it, an item's too (wiki, 2013).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.2 } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = MAGIC_DAMAGE, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
        { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
        { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
            MathOp = MO_DIVIDE } },
        { Function = BBIf, Params = { Src1Var = "Part", Value2 = 0.4, CompareOp = CO_LESS_THAN }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "executionerscalling_tar.troy", BindObjectVar = "Target",
              BoneName = "Head", TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
              FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Target", BuffName = "Internal_50MS",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "GrievousWound",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1,
              Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
