-- Lulu, Pix, Faerie Companion: one bolt (Data*ExtraSpell1: extra slot 0). NOT RETAIL: written for Amberline (150/scripts/README.md).
-- Each bolt deals 3 + 4 per two levels (9 to 105 for the three), with no ability power: V3.01 notes ("9 + 12 every 2 levels") and a 3.12 replay (2.97 at
-- levels 1 and 2, 6.87 at 3 and 4, 10.58 at 5 and 6, 14.29 at 7 and 8 on minions of about 1 magic resistance; the tooltip sent is 9, 21, 33, 45).
-- Pix is the caster (LuluFaerieMultishot); the damage is Lulu's: Riot's 1.0.0.150/151 replays name Lulu as the source of each bolt's
-- damage packet (0x62). Lulu is Pix's owner (the gold redirect of its spawn).
BuffName = nil
TargetExecuteBuildingBlocks = {
  { Function = BBGetPetOwner, Params = { PetVar = "Attacker", DestVar = "Lulu" } },
  { Function = BBIf, Params = { Src1Var = "Lulu", Src2Var = "Nothing", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lulu", SrcVar = "Attacker" } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lulu", Src2Var = "Target", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Lulu", DestVar = "HeroLevel" } },
    { Function = BBMath, Params = { Src1Var = "HeroLevel", Src1Value = 0, Src2Value = 1, DestVar = "Steps", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 2, DestVar = "Steps", MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 0, DestVar = "Steps", MathOp = MO_ROUNDDOWN } },
    { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 4, DestVar = "Damage", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Value = 3, DestVar = "Damage", MathOp = MO_ADD } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Lulu", CallForHelpAttackerVar = "Lulu", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "lulubasicattack_tar.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", Flags = 0, FOWTeam = TEAM_UNKNOWN,
        SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false,
        UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "Hit" } },
  } },
}
