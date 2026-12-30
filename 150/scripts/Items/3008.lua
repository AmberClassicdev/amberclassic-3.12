-- NOT RETAIL. Manamune (Crystal Scar) (3.12). Client text of 3.12: "[client text]" One charge comes back every 3 seconds.
-- The bonus belongs to the hero: it moves on when the item is upgraded, and is lost when no such item is held. Riot's 3.12 replays: tooltip
-- @f1@ is the bonus mana; when the last charge is spent the time until the next one is the slot's cooldown. At 750 the item becomes 3043 in
-- the same slot (Riot's 3.12 replays, 0.2 seconds after the charge); Archangel's Staff goes before Manamune and the charge starts again at
-- 0 (wiki, 2013).
OnActivateBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "TearOfTheGoddessTrack" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "TearBonusMana", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "TearCharges", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TearBonusMana", ValueVarTable = "CharVars", Index = 1,
      SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3007, 3003, 3008, 3004, 3073, 3070}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncFlatPARPoolMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 0, DeltaVar = "TearBonusMana",
        DeltaVarTable = "CharVars" } },
  } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3004, 3008, 3042, 3043}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIfPARTypeEquals, Params = { OwnerVar = "Owner", PARType = PAR_MANA }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.02, DestVar = "Bonus", DestVarTable = "InstanceVars",
        MathOp = MO_MULTIPLY } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTrack", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TearOfTheGoddessTrack",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3007, 3003, 3008, 3004, 3073, 3070}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 3, TrackTimeVar = "TearTick", TrackTimeVarTable = "CharVars",
        ExecuteImmediately = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
            DestVar = "TearCharges", DestVarTable = "CharVars", MathOp = MO_ADD } },
      } },
    } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TearBonusMana", ValueVarTable = "CharVars", Index = 1,
      SlotNumber = 0, SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBIf, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Value2 = 750, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
        ItemIDs = {3003, 3007, 3004, 3008}, DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "TearBonusMana", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBReplaceItem312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemID = 3043 } },
    } },
  } },
}
ItemOnSpellCastBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
        ItemIDs = {3007, 3003, 3008, 3004, 3073, 3070}, DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "TearoftheGoddess_itm.troy", BindObjectVar = "Owner",
            TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 8,
            DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_ADD } },
        { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 750,
            DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_MIN } },
        { Function = BBMath, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
            DestVar = "TearCharges", DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
        { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBGetTime, Params = { DestVar = "Now" } },
          { Function = BBMath, Params = { Src1Var = "TearTick", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
              DestVar = "Wait", MathOp = MO_SUBTRACT } },
          { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Value = 3, DestVar = "Wait", MathOp = MO_ADD } },
          { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 0,
              SrcVar = "Wait" } },
        } },
      } },
    } },
  } },
}
-- 3.11 and 3.12 replays (Anivia, Singed, Karthus, Ashe): mana a script takes from the holder (the ticks of a toggled spell, Frost Shot) uses a
-- charge as a cast does; switching the spell on uses none.
ItemOnSpendMana312BuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3007, 3003, 3008, 3004, 3073, 3070}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "TearoftheGoddess_itm.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 8,
          DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 750,
          DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_MIN } },
      { Function = BBMath, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
          DestVar = "TearCharges", DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
      { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBGetTime, Params = { DestVar = "Now" } },
        { Function = BBMath, Params = { Src1Var = "TearTick", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
            DestVar = "Wait", MathOp = MO_SUBTRACT } },
        { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Value = 3, DestVar = "Wait", MathOp = MO_ADD } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 0,
            SrcVar = "Wait" } },
      } },
    } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3004, 3008},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "TearoftheGoddess_itm.troy", BindObjectVar = "Owner",
              TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
              FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 8,
              DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_ADD } },
          { Function = BBMath, Params = { Src1Var = "TearBonusMana", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 750,
              DestVar = "TearBonusMana", DestVarTable = "CharVars", MathOp = MO_MIN } },
          { Function = BBMath, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
              DestVar = "TearCharges", DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
          { Function = BBIf, Params = { Src1Var = "TearCharges", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBGetTime, Params = { DestVar = "Now" } },
            { Function = BBMath, Params = { Src1Var = "TearTick", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
                DestVar = "Wait", MathOp = MO_SUBTRACT } },
            { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Value = 3, DestVar = "Wait", MathOp = MO_ADD } },
            { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 0,
                SrcVar = "Wait" } },
          } },
        } },
      } },
    } },
  } },
}
