-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- League of Draven (patch notes V3.9 and V3.11, 3.12 tooltip): a stack of Adoration (DravenPassiveStacks) for each axe caught (DravenSpinningReturn) and
-- each minion or monster killed; a champion killed gives 50 gold and 2 more per stack and takes them all; his death takes half of them (31 to 15,
-- 25 to 12, 40 to 20 in a 3.12 replay). Tooltip values in that replay: 2, the gold earned, the best reward, 50.
-- Riot sends the stacks as the number of a counter buff (type 26, 0 to 177 in the replays); the count is CharVars.Adoration.
-- It also draws the Spinning Axes in hand, from the number of DravenSpinningAttack stacks: the first axe spins in the right hand
-- (spell1_spin_right), a second in the left (spell1_spin_left, ended by spell1_spin_left_stop), each with draven_q_buf.troy on the hand (target bone weapon_b1, as Riot's traffic: 734 of 734),
-- and Draven runs and stands with one arm or both arms out (run_Rarm_out, idle1_Rarm_out, run_BothArms, idle1_BothArms). All these clips
-- are in the 150 Draven_Base.blnd; when each is played follows the RiotZed 4.17 kit's captured traffic (the 150 server's own calls are
-- not in the client). Flags as in Riot's traffic (1.0.0.151 replays, Draven unchanged in 151): the spin clips loop (0x01). The left axe
-- also carries DravenSpinningLeft (CombatEnchancer, 5.75 s, added with spell1_spin_left in that traffic, 72 of 72).
-- While an axe is in hand the attack is one of the four Spinning Axe attack spells of the 150 client, each with its clip and its hand in
-- its own record: DravenSpinningAttack (Attack1, R_hand) and DravenSpinningAttackCrit (Crit, R_hand) with one axe, DravenSpinningAttack2
-- (Attack2, L_hand) and DravenSpinningAttack2Crit (Crit_Left, L_hand) with two. Draven's record has slots for the right-hand pair only
-- (ExtraSpell3 and ExtraSpell5), so the left-hand pair is named into the same two slots (BBSetSpell). That the left axe leaves first when
-- both hands are full is the RiotZed 4.17 kit's reading (no 2012 source).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AdorationGold", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AdorationBest", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "ShownAxes", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RecallSounds", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "LeftOnly", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "WindDown", SrcValue = 0 } },
}
-- How his attacks leave, as in Riot's traffic (1.0.0.151 replays, four games, 1 511 plain attacks and 650 with an axe; Draven unchanged in 151):
-- * Without an axe the attack is his plain one (BasicAttack packet, slot 0x40 right hand, 0x41 left hand, 0x44 critical). As it leaves,
--   ExtraSpell6 is named after the throw and that spell flies to the target: DravenAttackP_R for slot 0x40 (549 of 549), DravenAttackP_L for 0x41
--   (585 of 585), DravenAttackP_RC for 0x44; the 150 stubs of DravenBasicAttack, DravenBasicAttack2 and DravenCritAttack preload the same three.
-- * With an axe the attack is cast as DravenSpinningAttack / ...Crit (two axes: DravenSpinningAttack2 / ...2Crit): the pair is named into
--   ExtraSpell3 and ExtraSpell5 and set as his attack just before each cast, and unset as it leaves. Which hand throws first with two is
--   the RiotZed 4.17 kit's reading (no 2012 source).
-- * A plain attack that finds an axe in hand when it leaves (one caught during its windup) throws it: DravenAttackP_RQ from any slot (73).
-- * The axe is spent as the attack leaves (0.07 to 0.23 s after the cast, its hit up to 0.55 s later), not at the hit.
-- * On a turret the attack stays the plain one and keeps the axe (80 attacks of 80). As it leaves, the axes in hand start their 5.75 s again, on
--   turrets, inhibitors and the Nexus alike (3.11 replays, every such attack of two games; no attack of this kind in the 3.12 replays).
-- What a missed attack does with an axe was not seen: it keeps it here.
BuffOnPreAttackBuildingBlocks = {
  { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Axes", TargetVar = "Owner", CasterVar = "Owner", BuffName = "DravenSpinningAttack" } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Axes", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Axes", SrcValue = 0 } },
  } },
  -- While the axe is on its way back his right hand is empty: a plain attack takes the left-hand clips (Riot, four games of 3.11 and 3.12: 438 of
  -- 459 such attacks, none of the 514 others), until the next attack with the axe back.
  { Function = BBSetVarInTable, Params = { DestVar = "LeftOnly", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Axes", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "DravenSpinningReturnCatch" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LeftOnly", SrcValue = 1 } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Axes", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenSpinningAttack", TargetVar = "Owner" } },
      { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenSpinningAttackCrit", TargetVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenSpinningAttack2", TargetVar = "Owner" } },
      { Function = BBSetSpell, Params = { SlotNumber = 4, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenSpinningAttack2Crit", TargetVar = "Owner" } },
    } },
    { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 2, CriticalSpellSlot = 4, CancelAttack = false, AutoAttackSpellLevel = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "LeftOnly", Src2Var = "LeftOnly", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "LeftOnly", DestVarTable = "CharVars", SrcVar = "LeftOnly" } },
    { Function = BBIf, Params = { Src1Var = "LeftOnly", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Attack2", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit", OverrideAnim = "Crit_Left", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit", OwnerVar = "Owner" } },
    } },
  } },
}
-- AttackSlot (NOT RETAIL, set by the server): the slot of the attack that leaves, 0 to 3 normal, 4 critical, 5 and 6 miss and dodge, -1 when it
-- was cast with an axe. The right-hand axe leaves with Spell1_RWpn_off, looped and unblended (flags 0x81): one axe in hand, never with
-- the left-hand pair; the catch clip is the next one (411 of 593), else the next spin.
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Axes", TargetVar = "Owner", CasterVar = "Owner", BuffName = "DravenSpinningAttack" } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Axes", SrcValue = 0 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinning", ResetDuration = 5.75 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinningAttack", ResetDuration = 5.75 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinningLeft", ResetDuration = 5.75 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Axes", SrcValue = 0 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinning", ResetDuration = 5.75 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinningAttack", ResetDuration = 5.75 } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "DravenSpinningLeft", ResetDuration = 5.75 } },
  } },
  { Function = BBIf, Params = { Src1Var = "AttackSlot", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Axes", SrcValue = 0 } },
  } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AxeThrown", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AxeCaughtInSwing", SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "AttackSlot", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Axes", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenAttackP_RQ", TargetVar = "Owner" } },
      { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AxeCaughtInSwing", SrcValue = true } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "AttackSlot", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenAttackP_RC", TargetVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "AttackSlot", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenAttackP_L", TargetVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "DravenAttackP_R", TargetVar = "Owner" } },
    } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Target", PosVar = "Target", EndPosVar = "Target", SlotType = ExtraSlots, SlotNumber = 5, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Axes", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Axes", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_RWpn_off", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = false, Lock = false } },
    } },
    { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "AxeThrown", SrcValue = 1 } },
    { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenSpinningAttack", NumStacks = 1 } },
  } },
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
}
-- The recall's sound: the 150 DravenPassive preloads draven_recall_sound.troy and its Soul Reaper variant. In the 1.0.0.151 replays (Draven
-- unchanged in 151, 29 recalls) it starts 0.01 to 0.26 s after the Recall buff and is taken down 0.01 to 0.26 s after that buff ends, recall
-- finished or not: this buff's update looks for Recall. The _reaper variant for skin 1 is a choice (no replay of the skin).
-- The axes in hand are drawn at once (replays: spell1_spin_right and draven_q_buf.troy in the packet of the Spinning Axe cast answer, 183 of 183):
-- the buff updates every step (TickRate 0.03 in CharScriptDraven); its tooltip and the recall's sound keep the 0.25 s of an ordinary buff.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TrackTimeVarTable = "InstanceVars", TrackTimeVar = "SlowUpdate", ExecuteImmediately = true, TimeBetweenExecutions = 0.25 }, SubBlocks = {
    -- League of Draven's tooltip.
    { Function = BBSetBuffToolTipVar, Params = { Value = 2, Index = 1 } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "AdorationGold", ValueVarTable = "CharVars", Index = 2 } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "AdorationBest", ValueVarTable = "CharVars", Index = 3 } },
    -- @f4@, the 50 bonus gold (3.12 replays), is not sent: the server's tooltip packet carries three numbers, the 3.12 one five.
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Nothing", BuffName = "Recall" }, SubBlocks = {
      { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "RecallSounds", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RecallSounds", SrcValue = 1 } },
        -- His own recall: beam while it lasts, then Beam_Winddown in place of the idle for 2 s (3.11, skins 0 and 1; the third skin's file has no
        -- Beam_Winddown).
        { Function = BBPlayAnimation, Params = { AnimationName = "beam", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = true, Lock = false } },
        { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "DravenSkin" } },
        { Function = BBIf, Params = { Src1Var = "DravenSkin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "draven_recall_sound_reaper.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "RecallSound", EffectIDVarTable = "CharVars" } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "draven_recall_sound.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "RecallSound", EffectIDVarTable = "CharVars" } },
        } },
      } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "RecallSounds", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "RecallSounds", SrcValue = 0 } },
        { Function = BBSpellEffectRemove, Params = { EffectIDVar = "RecallSound", EffectIDVarTable = "CharVars" } },
        { Function = BBStopCurrentOverrideAnimation, Params = { AnimationName = "beam", TargetVar = "Owner", Blend = true } },
        { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "DravenSkin" } },
        { Function = BBIf, Params = { Src1Var = "DravenSkin", Value2 = 2, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "ShownAxes", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "beam_winddown", OwnerVar = "Owner" } },
            { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
            { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 2, DestVar = "WindDown", DestVarTable = "CharVars", MathOp = MO_ADD } },
          } },
        } },
      } },
      { Function = BBElseIf, Params = { Src1VarTable = "CharVars", Src1Var = "WindDown", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
        { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "WindDown", Src2VarTable = "CharVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "WindDown", SrcValue = 0 } },
          { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "ShownAxes", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
          } },
        } },
      } },
    } },
  } },
  { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Count", TargetVar = "Owner", CasterVar = "Owner", BuffName = "DravenSpinningAttack" } },
  { Function = BBIf, Params = { Src1Var = "Count", Src2VarTable = "CharVars", Src2Var = "ShownAxes", CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "ShownAxes", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "spell1_spin_right", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = true, Lock = false } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "draven_q_buf.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "R_Hand", TargetBoneName = "weapon_b1", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "AxeRight", EffectIDVarTable = "CharVars" } },
      -- 3.11 (3a68cd2c): the second skin adds a light to each axe he spins (167 and 12).
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "DravenSkin" } },
      { Function = BBIf, Params = { Src1Var = "DravenSkin", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { EffectName = "draven_skn2_weaponglow01.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "R_Hand", TargetBoneName = "weapon_b1", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "GlowRight", EffectIDVarTable = "CharVars" } } } },
    } },
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenSpinningLeft", IsHiddenOnClient = true, BuffAddType = BUFF_RENEW_EXISTING, BuffType = BUFF_CombatEnchancer, Duration = 5.75, MaxStack = 1, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
      { Function = BBPlayAnimation, Params = { AnimationName = "spell1_spin_left", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = true, Lock = false } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "draven_q_buf.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "L_Hand", TargetBoneName = "weapon_b1", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "AxeLeft", EffectIDVarTable = "CharVars" } },
      -- 3.11 (3a68cd2c): the second skin adds a light to each axe he spins (167 and 12).
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "DravenSkin" } },
      { Function = BBIf, Params = { Src1Var = "DravenSkin", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { EffectName = "draven_skn2_weaponglow02.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "L_Hand", TargetBoneName = "weapon_b1", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "GlowLeft", EffectIDVarTable = "CharVars" } } } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Count", Src2VarTable = "CharVars", Src2Var = "ShownAxes", CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1VarTable = "CharVars", Src1Var = "ShownAxes", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenSpinningLeft", ResetDuration = 0 } },
      { Function = BBPlayAnimation, Params = { AnimationName = "spell1_spin_left_stop", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = true, Lock = false } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AxeLeft", EffectIDVarTable = "CharVars" } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "GlowLeft", EffectIDVarTable = "CharVars" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DravenSpinning", ResetDuration = 0 } },
      { Function = BBStopCurrentOverrideAnimation, Params = { AnimationName = "spell1_spin_right", TargetVar = "Owner", Blend = true } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AxeRight", EffectIDVarTable = "CharVars" } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "GlowRight", EffectIDVarTable = "CharVars" } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Count", Src2VarTable = "CharVars", Src2Var = "ShownAxes", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Joke", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OwnerVar = "Owner" } },
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "run_Rarm_out", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "idle1_Rarm_out", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OverrideAnim = "Raw_idle1", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "idle1_Rarm_out", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OverrideAnim = "idle1_Rarm_out", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "idle1_Rarm_out", OwnerVar = "Owner" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "run_BothArms", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "idle1_BothArms", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle2", OverrideAnim = "Idle1", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Joke", OverrideAnim = "idle1_BothArms", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Laugh", OverrideAnim = "idle1_BothArms", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "idle1_BothArms", OwnerVar = "Owner" } },
    } },
    { Function = BBSetVarInTable, Params = { DestVarTable = "CharVars", DestVar = "ShownAxes", SrcVar = "Count" } },
  } },
}
BuffOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Adoration", SrcVar = "Adoration", SrcVarTable = "CharVars" } },
      { Function = BBMath, Params = { Src1Var = "Adoration", Src1Value = 0, Src2Value = 2, DestVar = "Reward", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Reward", Src1Value = 0, Src2Value = 50, DestVar = "Reward", MathOp = MO_ADD } },
      { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "Reward" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Adoration", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "DravenPassiveStacks", Counter = 0, CounterVar = "Adoration", CounterVarTable = "CharVars" } },
      -- The cash-in is drawn on Draven (replays of 3.11 and 3.12): draven_base_p_lesser.troy for 1 to 22 stacks (10 kills), draven_base_p.troy for 42, 49
      -- and 177 (3 kills). The limit lies somewhere between 23 and 42: 42 is the lowest count seen with the large one.
      { Function = BBIf, Params = { Src1Var = "Adoration", Value2 = 42, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "draven_base_p.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "Nothing" } },
        } },
      { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "draven_base_p_lesser.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "Nothing" } },
        } },
      { Function = BBMath, Params = { Src1Var = "AdorationGold", Src1Value = 0, Src1VarTable = "CharVars", Src2Var = "Reward", Src2Value = 0, DestVar = "AdorationGold", DestVarTable = "CharVars", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "AdorationBest", Src1Value = 0, Src1VarTable = "CharVars", Src2Var = "Reward", Src2Value = 0, DestVar = "AdorationBest", DestVarTable = "CharVars", MathOp = MO_MAX } },
    } },
  { Function = BBElseIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Adoration", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 1, DestVar = "Adoration", DestVarTable = "CharVars", MathOp = MO_ADD } },
      { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "DravenPassiveStacks", Counter = 0, CounterVar = "Adoration", CounterVarTable = "CharVars" } },
    } },
}
BuffOnDeathBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Adoration", SrcVar = "Adoration", SrcVarTable = "CharVars" } },
  { Function = BBMath, Params = { Src1Var = "Adoration", Src1Value = 0, Src2Value = 2, DestVar = "Half", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Half", Src1Value = 0, Src2Value = 0, DestVar = "Adoration", DestVarTable = "CharVars", MathOp = MO_ROUNDDOWN } },
  { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "DravenPassiveStacks", Counter = 0, CounterVar = "Adoration", CounterVarTable = "CharVars" } },
}
