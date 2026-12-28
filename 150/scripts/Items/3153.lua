-- NOT RETAIL. Blade of the Ruined King (3.12). Client text of 3.12: "[client text]" The active is Spells/ItemSwordOfFeastAndFamine.lua. Riot's 3.12
-- replays still send half the attack damage as @f1@, which the 3.12 text does not print.
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3153},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.05, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
            { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
              { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Value = 60, DestVar = "Bonus", MathOp = MO_MIN } },
            } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                Damage = 0, DamageVar = "Bonus", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
          } },
        } },
      } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Half", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
