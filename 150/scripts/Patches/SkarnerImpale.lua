-- NOT RETAIL. SkarnerImpale (1.0.0.132 script: Skarner's R) with the 1.0.0.150 change "It will no longer finish casting if the target escapes
-- the range during the cast time" (patch notes V1.0.0.150, League of Legends wiki, revision of 8 November 2012). At the cast frame
-- (TargetExecute) the centre distance to the target is compared with 470; beyond it the suppression, the damage and Skarner's hold are not
-- applied. The notes do not give that range and it is not the CastRange of 350: Riot's 1.0.0.151 replays (no change to Skarner in its notes)
-- still impale a target that left it, 14 of 14 from 357 to 466 at the cast frame, by walking or by a dash. 44 more casts of 3.7 and 3.10 agree
-- (up to 456); the one that failed was at about 600. The limit is not known between 466 and 600. A cast that fails is given back:
-- SkarnerImpaleRangeCheck.
-- 1.0.0.150 also switched the record's hit effect off (HaveHitEffect 0) and its script, not shipped, preloads skarner_ult_tar_02.troy: Riot's
-- server drew it on the victim with Skarner's tail as the target bone (1.0.0.151 replays: 29 of 29, flags 0x20). The engine's pass does not repeat it.
local InRange = { Src1Var = "ImpaleGap", Value2 = 470, CompareOp = CO_LESS_THAN_OR_EQUAL }
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SkarnerImpale" }, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "ImpaleTargetPos" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "ImpaleTargetPos", DestVar = "ImpaleGap" } },
    { Function = BBIf, Params = InRange, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SkarnerImpaleBuff" }, Blocks = {
    { Function = BBIf, Params = InRange, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Blocks = {
    { Function = BBIf, Params = InRange, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "HP" }, Blocks = {
    { Function = BBIf, Params = InRange, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBIf, Params = InRange, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", TargetObjectVar = "Target", TargetBoneName = "tail_t",
          EffectName = "skarner_ult_tar_02.troy", Flags = 0, SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Cost", DestVarTable = "NextBuffVars", DataField = "ManaCost", DataFieldByLevel = true, LevelVar = "Level" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SkarnerImpaleRangeCheck", BuffAddType = BUFF_REPLACE_EXISTING,
          StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5, BuffVarsTable = "NextBuffVars",
          TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
}
