-- NOT RETAIL. Will of the Ancients (3.12). Client text of 3.12: "[client text]" Buffs and durations: Riot's 3.12 replays. Radius 1200: the record's EffectRadius and the 1.0.0.132 script (the 2013 wiki
-- says 1100).
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastAura", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3152},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "AP_Buff", DestVarTable = "NextBuffVars", SrcValue = 30 } },
        { Function = BBSetVarInTable, Params = { DestVar = "SpellVamp_Buff", DestVarTable = "NextBuffVars", SrcValue = 0.2 } },
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "WillOfTheAncientsSelf",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "WillOfTheAncientsFriendly",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBGetPetOwner, Params = { PetVar = "Owner", DestVar = "Caster" } },
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Caster", BuffName = "WillOfTheAncientsFriendly" }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "WillOfTheAncientsSelf",
                    BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                    Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              } },
            } },
            { Function = BBElseIf, Params = { Src1Var = "Unit", Src2Var = "Caster", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "WillOfTheAncientsFriendly",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
      } },
    } },
  } },
}
