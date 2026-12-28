-- NOT RETAIL. Nashor's Tooth (3.12). Client text of 3.12: "UNIQUE Passive: +20% Cooldown Reduction", "[client text]" @f1@ is 0.15 of the ability power (wiki, 2013; Riot's 3.12 replays).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3115},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.2 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Power" } },
  { Function = BBMath, Params = { Src1Var = "Power", Src1Value = 0, Src2Value = 0.15, DestVar = "Power", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Power", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3115},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
            { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Value = 0.15, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Value = 15, DestVar = "Bonus", MathOp = MO_ADD } },
            { Function = BBSpellEffectCreate, Params = { EffectName = "InterventionHeal_buf.troy", BindObjectVar = "Target",
                TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
                FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                Damage = 0, DamageVar = "Bonus", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
          } },
        } },
      } },
    } },
  } },
}
