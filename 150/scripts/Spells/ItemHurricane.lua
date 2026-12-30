-- NOT RETAIL. ItemHurricane, the orb of Runaan's Hurricane (3.12): each basic attack of a ranged holder sends ItemHurricaneAttack at two
-- more enemies within 375 of the target, the nearest first, champions not preferred (wiki, 2013). Riot's 3.12 replays: at the launch, extra
-- slot 7, and the orb is ItemHurricaneAnchor. Jinx sends ItemHurricaneJinxAttack with her rockets only (36 of 36), ItemHurricaneAttack
-- with her minigun (174 of 174).
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "ItemHurricaneAnchor.troy", BindObjectVar = "Owner",
      BoneName = "C_Buffbone_Glb_Layout_Loc", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Orb", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Orb", EffectIDVarTable = "InstanceVars" } },
}
CharOnLaunchAttackBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bolts", SrcValue = 0 } },
    { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 375,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 3,
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Bolts", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "Bolts", Src1Value = 0, Src2Value = 1, DestVar = "Bolts", MathOp = MO_ADD } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
            { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
                SpellName = "ItemHurricaneJinxAttack", TargetVar = "Owner" } },
          } },
          { Function = BBElse, Params = {}, SubBlocks = {
            { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
                SpellName = "ItemHurricaneAttack", TargetVar = "Owner" } },
          } },
          -- Riot: the bolts leave 125 above the holder (3.11 to 3.13 replays: 1 800 of 1 836 within 10).
          { Function = BBOffsetPosition312, Params = { PosVar = "Owner", FromVar = "Owner", ToVar = "Owner", Along = 0, Side = 0, Raise = 125, ResultVar = "Orb312" } },
          { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Unit", PosVar = "Unit", EndPosVar = "Unit",
              OverrideCastPosition = true, OverrideCastPosVar = "Orb312", SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
              FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
        } },
      } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
  } },
}
