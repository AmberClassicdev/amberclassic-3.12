-- NOT RETAIL. Lich Bane (3.12). Client text of 3.12: "[client text]" Order between the four items: Lich Bane, Trinity Force, Iceborn Gauntlet, Sheen (wiki, 2013). Riot's 3.12
-- replays (987 charges): a buff of 10 seconds, 1.50 seconds on the slot of every Spellblade item when the attack lands, and no new charge
-- before that time. The text says 2 seconds: the replays win. Damage: 50 + 0.75 of the ability power at the cast (wiki, 2013), magic, dealt
-- beside the hit; @f1@ is the ability power part.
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
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LichBane",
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
            { Function = BBMath, Params = { Src1Var = "SpellbladePower", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0.75,
                DestVar = "Extra", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 50, DestVar = "Extra", MathOp = MO_ADD } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                Damage = 0, DamageVar = "Extra", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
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
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Power" } },
  { Function = BBMath, Params = { Src1Var = "Power", Src1Value = 0, Src2Value = 0.75, DestVar = "Power", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Power", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
