-- NOT RETAIL. Shard of True Ice (3.12). Client text of 3.12: "[client text]" (shared with Kage's
-- Lucky Pick), "[client text]" (shared with Mana Manipulator). Radius
-- 1200: the record's EffectRadius and the 1.0.0.132 script (the 2013 wiki says 1100). The active is Spells/ItemGlacialSpike.lua. The
-- tooltip counts the gold earned (@f1@): Riot's 3.12 replays send it in steps of 1.25 every 2.5 seconds.
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Earned", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Earned", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3092, 3098},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatGoldPer10Mod, TargetVar = "Owner", Delta = 5 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 2.5, TrackTimeVar = "LastGold",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3092, 3098},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Earned", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1.25,
          DestVar = "Earned", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Earned", ValueVarTable = "InstanceVars", Index = 1,
          SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastAura", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3092, 3037},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "ManaRegenBonus", DestVarTable = "NextBuffVars", SrcValue = 1 } },
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ManaManipulatorAuraSelf",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ManaManipulatorAuraFriend",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBGetPetOwner, Params = { PetVar = "Owner", DestVar = "Caster" } },
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Caster", BuffName = "ManaManipulatorAuraFriend" }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ManaManipulatorAuraSelf",
                    BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                    Duration = 1.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              } },
            } },
            { Function = BBElseIf, Params = { Src1Var = "Unit", Src2Var = "Caster", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ManaManipulatorAuraFriend",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
      } },
    } },
  } },
}
