-- NOT RETAIL. Trinity Force (3.12). Client text of 3.12: "[client text]" Halved for ranged champions. "[client text]" Order between the four items: Lich Bane, Trinity Force, Iceborn Gauntlet, Sheen (wiki,
-- 2013). Riot's 3.12 replays (987 charges): a buff of 10 seconds, 1.50 seconds on the slot of every Spellblade item when the attack lands,
-- and no new charge before that time. The text says 2 seconds: the replays win. Damage: twice the base attack damage at the cast, in the
-- hit itself.
ItemOnSpellCastBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "SheenDelay" }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "SpellbladeBase",
          DestVarTable = "CharVars" } },
      { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SpellbladePower",
          DestVarTable = "CharVars" } },
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
          ItemIDs = {3100, 3078, 3025, 3057}, DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Sheen",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "BoltHit", Src1VarTable = "CharVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBGetTime, Params = { DestVar = "Now" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "Sheen" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LichBane" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ItemFrozenFist" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "SpellbladeHit", Src1VarTable = "CharVars", Src2Var = "Now", CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "LastFire", Src1VarTable = "InstanceVars", Src2Var = "Now", CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        } },
        -- An attack on a ward does not use the charge (patch notes, V3.03).
        { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Fires", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "LastFire", DestVarTable = "InstanceVars", SrcVar = "Now" } },
          { Function = BBSetVarInTable, Params = { DestVar = "SpellbladeHit", DestVarTable = "CharVars", SrcVar = "Now" } },
          { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 1.5 } },
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
              ItemIDs = {3100, 3078, 3025, 3057}, DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBMath, Params = { Src1Var = "SpellbladeBase", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 2,
                DestVar = "Extra", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Extra", Src2Value = 0,
                DestVar = "DamageAmount", MathOp = MO_ADD } },
          } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Sheen", ResetDuration = 0 } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LichBane", ResetDuration = 0 } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemFrozenFist",
              ResetDuration = 0 } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SheenDelay",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3184, 3078, 3044},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 10.0 } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 20 } },
        } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemPhageMiniSpeed",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3184, 3078, 3044},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 30.0 } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcValue = 60 } },
    } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemPhageSpeed",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
