-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vi, the Piltover Enforcer, 3.12.0.258: the buffs she always carries and the
-- charges of Excessive Force. Blast Shield (passive): an ability that damages an enemy gives a shield of 10 percent of her maximum health
-- for 3 s, once per 18 / 13 / 8 s from levels 1 / 7 / 12, not shortened by cooldown reduction (wiki, Vi, October 2013). Riot = the 3.11 and
-- 3.12 replays (6 games with Vi). Two charges of Excessive Force at most (record: MaxAmmo), one back every AmmoRechargeTime s, shortened by
-- cooldown reduction (Riot: 14 becomes 12.6 or 11.2); the first point gives both.
CharOnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "ViPass", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViPassiveMarker",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViWMarker",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViCaitTaunt",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "ViPassiveReady", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ViEAmmo", DestVarTable = "CharVars", SrcValue = 2 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ViENext", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "OtherPunch", DestVarTable = "CharVars", SrcValue = 0 } },
  -- Neon Strike Vi: her glasses are up (3.11 and 3.12 replays; what puts them down is not proven).
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "GlassesOff_Loop", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = false, Lock = false } },
  } },
}
CharOnLevelUpSpellBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Slot", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetSpellAmmo312, Params = { OwnerVar = "Owner", SlotNumber = 2, Ammo = 0, AmmoVar = "ViEAmmo",
        AmmoVarTable = "CharVars", Remaining = 0, Total = 0 } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}
-- Her quarter second passes, counted for the speed of Assault and Battery (ViR.lua).
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "ViPass", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "ViPass",
      DestVarTable = "CharVars", MathOp = MO_ADD } },
}
