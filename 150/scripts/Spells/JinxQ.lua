-- NOT RETAIL: written for Amberline (150/scripts/README.md). Switcheroo! (Q), 3.12.0.258: she changes weapon in the frame of the cast and Q
-- is ready again after 0.9 s whatever her cooldown reduction (341 casts, six games of 3.12). The buff of the same name is Fishbones, the
-- rocket launcher: Effect3 more range, Effect4 mana per rocket, 110 percent damage around the target (JinxQAttack). The attack is
-- JinxQAttack and JinxQAttack2 in turn, JinxQCritAttack for a critical one (SetAutocastSpellSlot after each rocket: Riot). Only the first
-- rocket after the change still has the minigun's attack speed (tooltip).
PersistsThroughDeath = true
SelfExecuteBuildingBlocks = {
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ", ResetDuration = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQIcon",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 0, Src = 0.9, BroadcastEvent = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQIcon", ResetDuration = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 0, Src = 0.9, BroadcastEvent = false } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBPlayAnimation, Params = { AnimationName = "Minigun_To_Rlauncher", ScaleTime = 0, TargetVar = "Owner", Loop = false,
      Blend = false, Lock = false, Riot312Bit16 = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "Next", DestVarTable = "InstanceVars", SrcValue = 2 } },
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 2, CriticalSpellSlot = 1,
      CancelAttack = false, AutoAttackSpellLevel = 1 } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run2", OverrideAnim = "R_Run2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run_FAST", OverrideAnim = "R_Run_FAST", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "R_Idle1", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OverrideAnim = "R_Idle2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle3", OverrideAnim = "R_Idle3", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Death", OverrideAnim = "R_Death", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "R_Attack1", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "R_Attack2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell1", OverrideAnim = "R_Spell1", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OverrideAnim = "R_Spell2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell3", OverrideAnim = "R_Spell3", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell3_RUN", OverrideAnim = "R_Spell3_RUN", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell4", OverrideAnim = "R_Spell4", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "R_Taunt", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "R_Joke", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OverrideAnim = "R_Laugh", OwnerVar = "Owner" } },
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBIf, Params = { Src1Var = "MS", Value2 = 381, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run", OwnerVar = "Owner" } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run_Fast", OwnerVar = "Owner" } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run_Haste", OwnerVar = "Owner" } },
  } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 0,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 2 } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxFresh", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Reach", Effect = 3, SpellName = "JinxQ", LevelVar = "Level" } },
  { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Reach" } },
  { Function = BBIf, Params = { Src1Var = "JinxFresh", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Haste", Effect = 1, SpellName = "JinxQ", LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Var = "JinxRamp", Src2VarTable = "CharVars", Src2Value = 0,
          DestVar = "Haste", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Value = 300, DestVar = "Haste", MathOp = MO_DIVIDE } },
      { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste" } },
    } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "JinxDrop", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "JinxDrop", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBMath, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "JinxRamp",
        DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "JinxRamp", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQRamp",
          BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 3, NumberOfStacks = 0,
          NumberOfStacksVar = "JinxRamp", NumberOfStacksVarTable = "CharVars", Duration = 2.5, BuffVarsTable = "NextBuffVars",
          TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
-- Without the mana for a rocket she goes back to the minigun, and Q goes on cooldown (wiki, October 2013).
BuffOnPreAttackBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Price", Effect = 4, SpellName = "JinxQ", LevelVar = "Level" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Mana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
  { Function = BBIf, Params = { Src1Var = "Mana", Src2Var = "Price", CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ", ResetDuration = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQIcon",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 0, Src = 0.9, BroadcastEvent = false } },
  } },
}
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Q_Rocket_Cas.troy", BindObjectVar = "Owner",
      BoneName = "Cstm_Buffbone_Rocket_Launcher", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Price", Effect = 4, SpellName = "JinxQ", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Value = -1, DestVar = "Price", MathOp = MO_MULTIPLY } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Price" } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxFresh", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBMath, Params = { Src1Value = 5, Src2Var = "Next", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Next",
      DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Next", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 2, CriticalSpellSlot = 1,
        CancelAttack = false, AutoAttackSpellLevel = 1 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 3, CriticalSpellSlot = 1,
        CancelAttack = false, AutoAttackSpellLevel = 1 } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBPlayAnimation, Params = { AnimationName = "Rlauncher_To_Minigun", ScaleTime = 0, TargetVar = "Owner", Loop = false,
      Blend = false, Lock = false, Riot312Bit16 = true } },
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run_FAST", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Death", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle3", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell3", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell3_RUN", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell4", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Joke", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OwnerVar = "Owner" } },
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBIf, Params = { Src1Var = "MS", Value2 = 370, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 2 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Fast", OwnerVar = "Owner" } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Haste", OwnerVar = "Owner" } },
  } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 0,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 1 } },
}
