-- NOT RETAIL. Locket of the Iron Solari (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique); "[client text]" Buffs and durations: Riot's 3.12 replays. Radius 1200: the record's
-- EffectRadius and the 1.0.0.132 script (the 2013 wiki says 1100). Shared with Aegis of the Legion (3105). The active is
-- Spells/IronStylus.lua; the tooltip's @f1@ is 10 for each level (3.12 replays).
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastAura", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3190, 3105},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ItemAegisoftheLegionAuraSelf",
                  BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner",
                  BuffName = "ItemAegisoftheLegionAuraFriend", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true,
                  BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0,
                  CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBGetPetOwner, Params = { PetVar = "Owner", DestVar = "Caster" } },
          { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
              Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Caster",
                  BuffName = "ItemAegisoftheLegionAuraFriend" }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner",
                    BuffName = "ItemAegisoftheLegionAuraSelf", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true,
                    BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 1.2, BuffVarsTable = "NextBuffVars", TickRate = 0,
                    CanMitigateDuration = false, IsHiddenOnClient = false } },
              } },
            } },
            { Function = BBElseIf, Params = { Src1Var = "Unit", Src2Var = "Caster", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner",
                  BuffName = "ItemAegisoftheLegionAuraFriend", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true,
                  BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0,
                  CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
        } },
      } },
    } },
  } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 10, DestVar = "ShieldBonus", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ShieldBonus", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}
