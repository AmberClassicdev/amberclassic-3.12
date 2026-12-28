-- NOT RETAIL. Banner of Command (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique), "[client text]" The aura has no name in 3.12. Radius 700: the record's
-- EffectRadius. Pets count as minions, clones do not (wiki, 2013). The active is Spells/ItemPromote.lua.
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastAura", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3060},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TabletOfCommand",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TabletOfCommandAlly",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBGetPetOwner, Params = { PetVar = "Owner", DestVar = "Caster" } },
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Caster", BuffName = "TabletOfCommandAlly" }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TabletOfCommand",
                    BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                    Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              } },
            } },
            { Function = BBElseIf, Params = { Src1Var = "Unit", Src2Var = "Caster", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TabletOfCommandAlly",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
      } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTroops",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3060},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
            Flags = "AffectFriends AffectMinions ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TabletOfCommandMinion",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
              Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}
