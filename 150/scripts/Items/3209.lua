-- NOT RETAIL. Spirit of the Elder Lizard (3.12). Client text of 3.12: "+10% Cooldown Reduction", "[client text]", "[client text]" f1 in Riot's 3.12 replays: 22 to 36, 4 + 2 for each level (levels 9 to 16 read); the buff is ItemLizardDoT.
-- Butcher: true damage is not raised (wiki, 2013). Only the strongest item of each named passive counts.
ItemOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "UnitTeam" } },
    { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
          ItemIDs = {3206, 3207, 3209, 1080, 1039}, DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.3, DestVar = "DamageAmount",
            MathOp = MO_MULTIPLY } },
      } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Burn", DestVarTable = "InstanceVars", SrcValue = 6 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 2, DestVar = "Burn", DestVarTable = "InstanceVars",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Burn", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 4, DestVar = "Burn",
      DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Burn", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_ATTACK }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3209},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBMath, Params = { Src1Var = "Burn", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0,
                DestVar = "Burn", DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemLizardDoT",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 3.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3209},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBMath, Params = { Src1Var = "Burn", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0,
                DestVar = "Burn", DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemLizardDoT",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 3.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELLAOE }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3209},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBMath, Params = { Src1Var = "Burn", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0,
                DestVar = "Burn", DestVarTable = "NextBuffVars", MathOp = MO_ADD } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemLizardDoT",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1,
                Duration = 3.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
