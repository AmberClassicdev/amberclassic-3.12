-- NOT RETAIL: written for Amberline (150/scripts/README.md). Undertow's axe in flight and its landing. Each unit it passes takes
-- OlafAxeThrowDamage and one olafSlow, of 1 s per 400 units between it and the point Olaf cast from, from 1 s to Effect3 s, shortened by
-- tenacity (Riot = the 3.12 replay with Olaf (one game). 1.2 s at 497, 1.79 at 773, 2.0 from 881 on; no unit slowed twice by a throw). The
-- axe that lands stays for Undertow's cooldown less 0.5 s, then OlafAxeExpirationTimer2's 0.25 s (Riot: 7.8 to 8.0 s for a cooldown of 8,
-- 6.2 to 6.4 for 6.4). Where it lands his team sees 300 around for 0.5 s (same replay, 43 of 43, on the landing point).
TargetExecuteBuildingBlocks = {
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "Here" } },
  { Function = BBDistanceBetweenPoints, Params = { Point1Var = "UndertowFrom", Point1VarTable = "CharVars", Point2Var = "Here",
      DestVar = "Time" } },
  { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Value = 400, DestVar = "Time", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Value = 1, DestVar = "Time", MathOp = MO_MAX } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Most", Effect = 3, SpellName = "OlafAxeThrowCast", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Var = "Most", Src2Value = 0, DestVar = "Time", MathOp = MO_MIN } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Slow", Effect = 2, SpellName = "OlafAxeThrowCast", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Slow", Src1Value = 0, Src2Value = -0.01, DestVar = "MoveSpeedMod",
      DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "olafSlow",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0,
      DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "OlafAxeThrowDamage",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "TargetPos", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "FacingPos", RequiredVarTable = "InstanceVars" } },
}
BuffOnMissileEndBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "FacingPos", SrcVar = "FacingPos", SrcVarTable = "InstanceVars" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSpawnMinion, Params = { Name = "HiddenMinion", Skin = "OlafAxe", AiScript = "idle.lua", PosVar = "TargetPos",
      Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = false, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
      IgnoreCollision = true, Placemarker = false, VisibilitySize = 0, DestVar = "Axe", GoldRedirectTargetVar = "Owner" } },
  { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 300, PosVar = "TargetPos", Duration = 0.5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Seen" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Axe", LocationVar = "FacingPos" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Life", DataField = "Cooldown", SpellName = "OlafAxeThrowCast",
      DataFieldByLevel = true, LevelVar = "Level" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Life", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Life",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Life", Src1Value = 0, Src2Value = 0.5, DestVar = "Life", MathOp = MO_SUBTRACT } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Axe", AttackerVar = "Owner", BuffName = "OlafAxeExpirationTimer",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Life", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
}
