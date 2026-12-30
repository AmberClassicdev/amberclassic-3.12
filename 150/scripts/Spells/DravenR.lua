-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Whirling Death's axes. Each unit struck takes DravenRCast's Effect1 (175/275/375) + Coefficient (1.1) bonus attack damage physical
-- damage, 8% less for each unit struck before it in the pass, down to Effect2 (40)%. Each step takes 8% of what is left (0.92 to the power of
-- the units struck), and the count starts again when the axes really start back, not when the turn is asked (3.11 replays: Maokai 125 then 161,
-- Anivia 190 then 206, Lee Sin 97 then 114, five minions 275, 253, 234, 216, 198). The first champion struck turns the axes back (BBTurnLineMissile, a native written for these scripts);
-- the way back is a new pass at full damage. On the way back the axes fly to Draven and end there.
-- The turn is not instant: the 150 DravenR file sets LineMissileBounces, LineMissileUsesAccelerationForBounce and MissileAccel 4500, so the
-- axes brake, stop and come back ("slowly reverses direction", the 150 tooltip). The clients are told the new end of the line with the 150
-- client's ChangeMissileTarget packet. Lead 835 is how far past the turn request the line ends, the figure the RiotZed 4.17 kit fitted to
-- captured traffic; no 2012 figure is known.
-- Shapes as Riot's 1.0.0.151 traffic: draven_r_tar.troy on the struck unit's spine (486 of 486); the recall sound unbound, aimed at Draven
-- (36 of 36), at the point where the axes stop (3.11 to 3.13 replays).
-- Soul Reaver Draven (skin 1) has his own impacts: the 150 client preloads draven_r_tar_shadow in this stub beside the base ones and ships the files, drawn
-- with the skin's own textures. Riot's 1.0.0.148 replay with the skin shows them.
TargetExecuteBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "RShare", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "RFloor", Src2VarTable = "CharVars", Src2Value = 0, MathOp = MO_MAX, DestVar = "Factor" } },
  { Function = BBMath, Params = { Src1Var = "RDamage", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Factor", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "Damage" } },
  { Function = BBApplyDamage, Params = { TargetVar = "Target", AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", Damage = 0, DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "DravenSkin" } },
  { Function = BBIf, Params = { Src1Var = "DravenSkin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "draven_r_tar_shadow.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "spine", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "draven_r_tar.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "spine", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  } },
  -- And the base one again, whatever the skin (Riot's replays: twice on 238 hits of 248 in 1.0.0.151; with Soul Reaver, in 1.0.0.148, the
  -- skin's once and the base one once on 35 of 38). Why ten had one only is not known.
  { Function = BBSpellEffectCreate, Params = { EffectName = "draven_r_tar.troy", BindObjectVar = "Target", TargetObjectVar = "Target", BoneName = "spine", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  { Function = BBMath, Params = { Src1Var = "RShare", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0.92, MathOp = MO_MULTIPLY, DestVarTable = "CharVars", DestVar = "RShare" } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "RTurned", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBTurnLineMissile, Params = { MissileIDVar = "MissileNetworkID", MissileID = 0, Lead = 835 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenRDoublecast", ResetDuration = 0 } },
    } },
  } },
}
-- 1000 past the last floor (LineMissileLeavesMap312, looked at every 0.25 s) the axes turn by themselves, as on a hit. Six throws of six in the
-- replays of 3.11 to 3.13 that flew that far; with Draven dead (one of them) the axes are destroyed there instead.
LineMissileLeavesMap312 = 1000
SpellOnMissileOffMap312BuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RLost", SrcValue = true } },
    { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBTurnLineMissile, Params = { MissileIDVar = "MissileNetworkID", MissileID = 0, Lead = 835 } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenRDoublecast", ResetDuration = 0 } },
  } },
}
-- The axes stop and start back, about half a second after the turn was asked: the damage is whole again and the recall sound plays there, on every
-- kind of turn (the same replays). If Draven died in between they are destroyed (one case); once they are on their way back they reach his body.
SpellOnMissileTurn312BuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RShare", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RLost", SrcValue = true } },
    { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "draven_r_missile_recall_sound.troy", BindObjectVar = "Nothing", PosVar = "MissilePosition", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  } },
}
SpellOnMissileEndBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "RLost", Src1VarTable = "CharVars", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "draven_r_missile_end_sound.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenRDoublecast", ResetDuration = 0 } },
}
