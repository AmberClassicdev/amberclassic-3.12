-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Crippling Strike: Darius's next basic attack within 4 s is DariusNoxianTacticsONHAttack (ExtraSpell1). It deals 120/140/160/180/200% of
-- his attack damage (Effect4) and slows the target's movement and attack speed by 20/25/30/35/40% (Effect1) for 2 s (Effect3). The
-- cooldown (Cooldown, read at run time) starts when the buff ends, as Blitzcrank's PowerFist does, and its base is Effect2 (1) s shorter for
-- each Hemorrhage stack the target bore (the 150 tooltip). Reconstruction: the stacks are counted when the attack lands, so the stack that
-- attack applies may count; Effect5 (15-55) is not used.
-- While the strike is held Darius stands and runs with the axe raised: Spell2_Idle and Spell2_Run of the 150 animation file replace
-- Idle1, Idle2 and Run (the RiotZed 4.17 kit names the same three; there the stance ends about 0.3 s after the cast, here with the buff).
-- 3.11 to 3.13 replays: 20 more attack range while the strike is held (298 of 298 changes).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 20 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "DamagePercent", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "SlowPercent", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "SlowDuration", RequiredVarTable = "InstanceVars" } },
  { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION } },
  { Function = BBCancelAutoAttack, Params = { TargetVar = "Owner", Reset = true } },
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 0, CancelAttack = false, AutoAttackSpellLevel = 1 } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Spell2_Idle", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OverrideAnim = "Spell2_Idle", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell2_Run", OwnerVar = "Owner" } },
  -- Bioforge Darius (skin 2): the tubes fill, then drain, and are empty 2 s later (42 of 42 in a 3.11 replay).
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Tubefull", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
  } },
  -- darius_W_weapon_02.troy, the one weapon effect the 1.0.0.150 stub preloads instead of naming it among its AutoBuffActivateEffects
  -- (01, 03 and 04 the client draws itself), on BuffBone_Glb_Weapon_1 aimed at Weapon (RiotZed kit.darius.w-traffic: the bones of its 4.17
  -- successor), while the strike is held.
  { Function = BBSpellEffectCreate, Params = { EffectName = "darius_W_weapon_02.troy", BindObjectVar = "Owner", BoneName = "BuffBone_Glb_Weapon_1",
      TargetObjectVar = "Owner", TargetBoneName = "Weapon", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN,
      FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false,
      SpecificUnitOnlyVar = "Owner", EffectIDVar = "WeaponGlow", EffectIDVarTable = "InstanceVars" } },
  -- 3.12 replays (187 of 187 activations, both skins seen): the bracers' burst, the glow on the weapon, the frost and three puffs of steam. Only the
  -- frost is removed with the buff.
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_w_activate_zaunknight.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_frost_mist.troy", Flags = 0, EffectIDVar = "Frost312", EffectIDVarTable = "InstanceVars", BoneName = "BUFFBONE_CSTM_WEAPON_1", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_w_weapon_02_norse_king.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_CSTM_WEAPON_1", TargetObjectVar = "Owner", TargetBoneName = "BUFFBONE_CSTM_WEAPON_2", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_atomic_mist.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_CSTM_BL_CAPEPIPE", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_atomic_mist.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_CSTM_BR_CAPEPIPE", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_atomic_mist.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "Weapon", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "WeaponGlow", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Frost312", EffectIDVarTable = "InstanceVars" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
  { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "TubeDraining", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 2, DestVar = "TubesEmpty", DestVarTable = "CharVars", MathOp = MO_ADD } },
  } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, MathOp = MO_ADD, DestVar = "Multiplier" } },
  { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellLevel, OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SpellSlotValue = 1, DestVar = "Level" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "BaseCooldown", Effect = 0, DataField = "Cooldown", DataFieldByLevel = true, LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "BaseCooldown", Src1Value = 0, Src2Var = "WRefund", Src2VarTable = "CharVars", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "BaseCooldown" } },
  { Function = BBMath, Params = { Src1Var = "BaseCooldown", Src1Value = 0, Src2Value = 0, MathOp = MO_MAX, DestVar = "BaseCooldown" } },
  { Function = BBMath, Params = { Src1Var = "Multiplier", Src1Value = 0, Src2Var = "BaseCooldown", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "NewCooldown" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 1, Src = 0, BroadcastEvent = false, SrcVar = "NewCooldown" } },
  { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 1, TargetVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "DamagePercent", Src2VarTable = "InstanceVars", Src2Value = 0, MathOp = MO_MULTIPLY, DestVar = "DamageAmount" } },
    { Function = BBGetBuffCountFromAll, Params = { TargetVar = "Target", BuffName = "DariusHemo", DestVar = "HemoStacks" } },
    { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellLevel, OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SpellSlotValue = 1, DestVar = "WLevel" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "PerStack", Effect = 2, SpellName = "DariusNoxianTacticsONH", LevelVar = "WLevel" } },
    { Function = BBMath, Params = { Src1Var = "HemoStacks", Src1Value = 0, Src2Var = "PerStack", Src2Value = 0, MathOp = MO_MULTIPLY, DestVarTable = "CharVars", DestVar = "WRefund" } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "SlowPercent", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = -1, MathOp = MO_MULTIPLY, DestVarTable = "NextBuffVars", DestVar = "MoveSpeedMod" } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "DariusNoxianTacticsSlow", BuffAddType = BUFF_STACKS_AND_OVERLAPS, BuffType = BUFF_Slow, Duration = 0, DurationVar = "SlowDuration", DurationVarTable = "InstanceVars", MaxStack = 100, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
      } },
    } },
  } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DariusNoxianTacticsONH", ResetDuration = 0 } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "WRefund", SrcValue = 0 } },
  { Function = BBGetSpellEffect, Params = { DestVar = "AttackPercent", Effect = 4 } },
  { Function = BBMath, Params = { Src1Var = "AttackPercent", Src1Value = 0, Src2Value = 100, MathOp = MO_DIVIDE, DestVarTable = "NextBuffVars", DestVar = "DamagePercent" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Slow", Effect = 1 } },
  { Function = BBMath, Params = { Src1Var = "Slow", Src1Value = 0, Src2Value = 100, MathOp = MO_DIVIDE, DestVarTable = "NextBuffVars", DestVar = "SlowPercent" } },
  { Function = BBGetSpellEffect, Params = { DestVarTable = "NextBuffVars", DestVar = "SlowDuration", Effect = 3 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DariusNoxianTacticsONH", BuffAddType = BUFF_RENEW_EXISTING, BuffType = BUFF_CombatEnchancer, Duration = 4, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 1, Src = 0, BroadcastEvent = false } },
}
