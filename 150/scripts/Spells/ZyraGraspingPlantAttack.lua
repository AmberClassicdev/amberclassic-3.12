-- Zyra, Vine Lasher: a plant's shot (see ZyraThorn.lua / ZyraGraspingPlant.lua). NOT RETAIL: written for Amberline (150/scripts/README.md).
-- The damage is Zyra's: 26 + 6 per level of hers + Coefficient2 * AP of the spell that grew the plant, magic.
-- Sources (no 150 file holds the base figures; the tooltip computes them, @f3@): LoL Wikia, Zyra, rev 1462816 (2012-11-12; the line
-- "26 + (6 x level)" stands from rev 1049942 of 2012-10-02 on), and the wiki's patch history, V3.13: "32 - 134 (based on level)"
-- changed to 29.5 - 140 (RiotZed 4.17's 23 + 6.5 per level is that later figure). Measured in four 3.12
-- records: 62 at level 6, 80 at level 9. An extra plant that strikes the same target deals half (wiki, October 2013; the records show it from 0 to
-- 0.6 s after the full hit, and full hits again from 0.8 s on, but for one at 0.16 s: 0.7 s is a choice between the two). The lasher also slows by 30 % for 2 s (ZyraGraspingPlantSlow).
TargetExecuteBuildingBlocks = {
  { Function = BBGetPetOwner, Params = { PetVar = "Attacker", DestVar = "Zyra" } },
  { Function = BBIf, Params = { Src1Var = "Zyra", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Zyra", DestVar = "HeroLevel" } },
    { Function = BBMath, Params = { Src1Var = "HeroLevel", Src1Value = 0, Src2Value = 6, DestVar = "Damage", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Value = 26, DestVar = "Damage", MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Ratio", SpellName = "ZyraGraspingRoots", DataField = "Coefficient2" } },
    { Function = BBSetVarInTable, Params = { DestVar = "PlantShare", SrcValue = 1 } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Nothing", BuffName = "ZyraPlantHit312" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "PlantShare", SrcValue = 0.5 } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Zyra", BuffName = "ZyraPlantHit312",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 0.7,
          BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Zyra", CallForHelpAttackerVar = "Zyra", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 0,
        PercentOfAttackVar = "PlantShare", SpellDamageRatio = 0,
        SpellDamageRatioVar = "Ratio", PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.3 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Zyra", BuffName = "ZyraGraspingPlantSlow",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
        BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  } },
}
