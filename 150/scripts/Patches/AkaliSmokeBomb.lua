-- NOT RETAIL. AkaliSmokeBomb (1.0.0.132 script): entering the shroud fades Akali once. The cloud's scan and AkaliSmokeBombInternal both run on
-- 0.25 s: when the scan came in the step the 0.25 s fade ends, our server renewed the fade as it turned into AkaliSBStealth, so
-- akali_invis_cas.troy was drawn a second time over the stealth, on each entry. Riot's server drew it once and gave the stealth 0.26 s later
-- (306 fades for 304 stealths, 1.0.0.150/151 replays). The scan leaves a fade that is already running alone.
-- Twilight Shroud in 3.12 (patch notes V3.5 and V3.7): hidden at once on entering and shown at once on leaving, shown at the start of a cast or an attack,
-- vision of the area. 3.12 replays (2 games, 78 shrouds): the armor buff comes on entering, the stealth one poll (0.16 to 0.19 s) later, both together when the
-- shroud is cast on her own place or when a reveal just ended; both last the time the shroud has left and go when she steps out; an attack or a
-- cast takes the stealth away and it comes back 1.0 s after the last one. The radius (425) is the old script's.
-- 3.12: a champion is slowed once, for the time the shroud has left, and loses the slow on the way out; any other unit gets an Aura of 1 s
-- that is renewed (420 adds, replays of 3.11 and 3.12). Riot looks about every 0.065 s; this buff is updated every 0.25 s.
-- the 3.12 file of the script sets PersistsThroughDeath.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AkaliSmokeBombInternal" }, Blocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AkaliSmokeBombInternal" }, SubBlocks = {
      { Function = "Matched" },
    } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TrackTimeVar = "LastTimeExecuted" }, Count = 1, Blocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.2, TrackTimeVar = "LastShroud", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetTime, Params = { DestVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "EndTime", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Var = "Now", Src2Value = 0, DestVar = "Remaining", MathOp = MO_SUBTRACT } },
      { Function = BBDistanceBetweenObjects, Params = { DestVar = "Gap", ObjectVar1 = "Owner", ObjectVar2 = "Attacker" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Inside", SrcValue = false } },
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 425, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Remaining", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Inside", SrcValue = true } },
    } },
    } },
    } },
      { Function = BBIf, Params = { Src1Var = "Inside", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AkaliSBBuff" }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliHoldStealth" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Waited", DestVarTable = "InstanceVars", SrcValue = true } },
    } },
      { Function = BBElse, Params = {  }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBBuff", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "Remaining" } },
      { Function = BBIf, Params = { Src1Var = "Waited", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "Recall" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBStealth", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "Remaining" } },
    } },
    } },
      { Function = BBSetVarInTable, Params = { DestVar = "Waited", DestVarTable = "InstanceVars", SrcValue = false } },
    } },
    } },
      { Function = BBElse, Params = {  }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AkaliSBStealth" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AkaliHoldStealth" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "Recall" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBStealth", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 0, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false, DurationVar = "Remaining" } },
    } },
    } },
    } },
    } },
    } },
      { Function = BBElse, Params = {  }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBStealth", ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBBuff", ResetDuration = 0 } },
    } },
    } },
    { Function = "Matched" },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Unit", Src2Var = "Attacker", CompareOp = CO_EQUAL }, Count = 1, Blocks = {
    } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetTime, Params = { DestVar = "Now" } },
    { Function = BBGetBuffRemainingDuration, Params = { DestVar = "Left", TargetVar = "Owner", BuffName = "AkaliSmokeBomb" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "EndTime", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBDistanceBetweenObjects, Params = { DestVar = "Gap", ObjectVar1 = "Owner", ObjectVar2 = "Attacker" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Waited", DestVarTable = "InstanceVars", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 10, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Waited", DestVarTable = "InstanceVars", SrcValue = true } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = { { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBStealth", ResetDuration = 0 } }, { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "AkaliSBBuff", ResetDuration = 0 } } } },
  -- The sight of the area: 400 around the cast point for 8 s (50 of 50 in the 3.12 replays).
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBAddPosPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 400, PosVar = "TargetPos", Duration = 8, SpecificUnitsClientOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AkaliSBDebuff" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Attacker", BuffName = "AkaliSBDebuff" }, SubBlocks = {
        { Function = BBGetTime, Params = { DestVar = "SlowNow" } },
        { Function = BBMath, Params = { Src1Var = "EndTime", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "SlowNow", Src2Value = 0, DestVar = "SlowLeft", MathOp = MO_SUBTRACT } },
        { Function = BBIf, Params = { Src1Var = "SlowLeft", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = "Matched", Set = { BuffAddType = BUFF_REPLACE_EXISTING, Duration = 0, DurationVar = "SlowLeft" } },
        } },
      } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched", Set = { BuffType = BUFF_Aura, Duration = 1 } } } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Append = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "Owner", Range = 2000, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Left312",
        BuffNameFilter = "AkaliSBDebuff", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBDistanceBetweenObjects, Params = { DestVar = "Gap312", ObjectVar1 = "Owner", ObjectVar2 = "Left312" } },
      { Function = BBIf, Params = { Src1Var = "Gap312", Value2 = 425, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSpellBuffRemove, Params = { TargetVar = "Left312", AttackerVar = "Attacker", BuffName = "AkaliSBDebuff", ResetDuration = 0 } },
      } },
    } },
  } },
}
