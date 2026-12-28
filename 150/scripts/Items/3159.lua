-- NOT RETAIL. Grez's Spectral Lantern (3.12). Client text of 3.12: "[client text]" The active is Spells/HextechSweeper.lua.
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
            { Function = BBIf, Params = { CompareOp = CO_RANDOM_CHANCE_LESS_THAN, Value1 = 0.2 }, SubBlocks = {
              { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3159},
                  DestVar = "Counted" } },
              { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                    Damage = 200, DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                    SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
              } },
            } },
          } },
        } },
      } },
    } },
  } },
}
