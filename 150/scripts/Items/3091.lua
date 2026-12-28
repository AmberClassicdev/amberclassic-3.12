-- NOT RETAIL. Wit's End (3.12). Client text of 3.12: "[client text]", "[client text]" The stacks last 5 seconds (wiki, 2013). The buff names
-- are those of the 3.12 client's stub (WitsEndCounter, MaladyCounter); no 3.12 replay shows the item in use.
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3091},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "WitsEnd__tar_itm.troy", BindObjectVar = "Target",
                TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                Damage = 42, DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0,
                PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WitsEndCounter",
                BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 5,
                NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "MaladyCounter",
                BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 5,
                NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
