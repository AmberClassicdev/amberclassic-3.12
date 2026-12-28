-- NOT RETAIL. Ravenous Hydra (3.12). Client text of 3.12: "[client text]" "[client text]" Melee only. Centre: the target; 60% up to 185, down to 20% at 385 (radii: wiki, 2013). A second
-- target within 0.05 seconds does not cleave again (wiki, 2013). The active is Spells/ItemTiamatCleave.lua. Life steal applies at half its
-- value to the cleave (wiki, 2013).
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "BoltHit", Src1VarTable = "CharVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3074, 3077},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBGetTime, Params = { DestVar = "Now" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Cleaves", SrcValue = true } },
            { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "LastCleave", Src2VarTable = "CharVars",
                Src2Value = 0, DestVar = "Gap", MathOp = MO_SUBTRACT } },
            { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 0.05, CompareOp = CO_LESS_THAN }, SubBlocks = {
              { Function = BBIf, Params = { Src1Var = "CleaveTarget", Src1VarTable = "CharVars", Src2Var = "Target",
                  CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Cleaves", SrcValue = false } },
              } },
            } },
            { Function = BBIf, Params = { Src1Var = "Cleaves", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "LastCleave", DestVarTable = "CharVars", SrcVar = "Now" } },
              { Function = BBSetVarInTable, Params = { DestVar = "CleaveTarget", DestVarTable = "CharVars", SrcVar = "Target" } },
              { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "Centre" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "TiamatMelee_itm_hydra.troy", BindObjectVar = "Nothing",
                  PosVar = "Centre", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                  SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
                  FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Centre", Range = 385,
                  Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
                { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Unit", PointVar = "Centre", DestVar = "Distance" } },
                  { Function = BBMath, Params = { Src1Var = "Distance", Src1Value = 0, Src2Value = 185, DestVar = "Out",
                      MathOp = MO_SUBTRACT } },
                  { Function = BBMath, Params = { Src1Var = "Out", Src1Value = 0, Src2Value = 200, DestVar = "Out", MathOp = MO_DIVIDE } },
                  { Function = BBMath, Params = { Src1Var = "Out", Src1Value = 0, Src2Value = 0, DestVar = "Out", MathOp = MO_MAX } },
                  { Function = BBMath, Params = { Src1Var = "Out", Src1Value = 0, Src2Value = 1, DestVar = "Out", MathOp = MO_MIN } },
                  { Function = BBMath, Params = { Src1Var = "Out", Src1Value = 0, Src2Value = 0.4, DestVar = "Out", MathOp = MO_MULTIPLY } },
                  { Function = BBMath, Params = { Src1Value = 0.6, Src2Var = "Out", Src2Value = 0, DestVar = "Part", MathOp = MO_SUBTRACT } },
                  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Splash",
                      MathOp = MO_MULTIPLY } },
                  { Function = BBSpellEffectCreate, Params = { EffectName = "globalhit_physical.troy", BindObjectVar = "Unit",
                      TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
                  { Function = BBGetPAROrHealth, Params = { DestVar = "Before", OwnerVar = "Unit", Function = GetHealth,
                      PARType = PAR_MANA } },
                  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit",
                      Damage = 0, DamageVar = "Splash", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                      PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                      IgnoreDamageCrit = true } },
                  { Function = BBGetStat, Params = { Stat = GetPercentLifeStealMod, TargetVar = "Owner", DestVar = "Steal" } },
                  { Function = BBGetPAROrHealth, Params = { DestVar = "After", OwnerVar = "Unit", Function = GetHealth, PARType = PAR_MANA } },
                  { Function = BBMath, Params = { Src1Var = "Before", Src1Value = 0, Src2Var = "After", Src2Value = 0, DestVar = "Dealt",
                      MathOp = MO_SUBTRACT } },
                  { Function = BBMath, Params = { Src1Var = "Dealt", Src1Value = 0, Src2Var = "Steal", Src2Value = 0, DestVar = "Dealt",
                      MathOp = MO_MULTIPLY } },
                  { Function = BBMath, Params = { Src1Var = "Dealt", Src1Value = 0, Src2Value = 0.5, DestVar = "Dealt",
                      MathOp = MO_MULTIPLY } },
                  { Function = BBIf, Params = { Src1Var = "Dealt", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
                    { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Dealt" } },
                  } },
                } },
              } },
            } },
          } },
        } },
      } },
    } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "LastCleave", Src1VarTable = "CharVars", Value2 = nil, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "LastCleave", DestVarTable = "CharVars", SrcValue = -1 } },
  } },
}
