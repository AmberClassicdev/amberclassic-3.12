-- NOT RETAIL. Maw of Malmortius (3.12). Client text of 3.12: "[client text]", "[client text]" The shield is the buff Hexdrinker.
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = MAGIC_DAMAGE, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3156, 3155},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "HexdrinkerTimer" }, SubBlocks = {
          { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "Hexdrinker" }, SubBlocks = {
            { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
            { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth,
                PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "DamageAmount", Src2Value = 0, DestVar = "After",
                MathOp = MO_SUBTRACT } },
            { Function = BBMath, Params = { Src1Var = "After", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "After",
                MathOp = MO_DIVIDE } },
            { Function = BBIf, Params = { Src1Var = "After", Value2 = 0.3, CompareOp = CO_LESS_THAN }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "ShieldHealth", SrcValue = 400 } },
              { Function = BBIf, Params = { Src1Var = "ShieldHealth", Src2Var = "DamageAmount", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
                { Function = BBMath, Params = { Src1Var = "ShieldHealth", Src1Value = 0, Src2Var = "DamageAmount", Src2Value = 0,
                    DestVar = "ShieldHealth", DestVarTable = "NextBuffVars", MathOp = MO_SUBTRACT } },
                { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
              } },
              { Function = BBElse, Params = {}, SubBlocks = {
                { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "ShieldHealth", Src2Value = 0,
                    DestVar = "DamageAmount", MathOp = MO_SUBTRACT } },
                { Function = BBSetVarInTable, Params = { DestVar = "ShieldHealth", DestVarTable = "NextBuffVars", SrcValue = 0 } },
              } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "hexTech_dmg_shield_birth.troy", BindObjectVar = "Owner",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "hexTech_dmg_shield_onHit_01.troy", BindObjectVar = "Owner",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "hexTech_dmg_shield_onHit_02.troy", BindObjectVar = "Owner",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Hexdrinker",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                  NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                  IsHiddenOnClient = false } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "HexdrinkerTimer",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 90, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 90 } },
            } },
          } },
        } },
      } },
    } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Rage", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
      MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Part", Src2Value = 0, DestVar = "Missing", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Missing", Src1Value = 0, Src2Value = 0.02, DestVar = "Rage", DestVarTable = "InstanceVars",
      MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Rage", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "Rage",
      DestVarTable = "InstanceVars", MathOp = MO_ROUNDDOWN } },
  { Function = BBMath, Params = { Src1Var = "Rage", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 35, DestVar = "Rage",
      DestVarTable = "InstanceVars", MathOp = MO_MIN } },
  { Function = BBMath, Params = { Src1Var = "Rage", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "Rage",
      DestVarTable = "InstanceVars", MathOp = MO_MAX } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3156},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Rage",
        DeltaVarTable = "InstanceVars" } },
  } },
}
