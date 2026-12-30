-- NOT RETAIL. TrundleTrollSmash (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads. Riot's 3.11 server (one game, 71 Chomps): trundle_q_trollsmash_buf on the jaw bone each
-- time, and temp_trundle_q_ampedq beside it when TrundleQ still runs (68 of 71 follow that rule, the other three are without the effect). Its id is kept
-- past the buff: it is removed at the end of TrundleTrollSmash and at the end of TrundleQ.
-- The bite is Trundle's attack itself, as on Riot's 3.11 server: the attack spell is set to TrundleQ with the buff and set back with it (79 and 79), the
-- bite takes the windup of an attack at his attack speed (69 of 69; patch notes V3.6: "Animation speed scales with Trundle's attack speed"), it lands and
-- spends the buff at the end of that windup (69 of 69), on turrets and buildings too (3 of 3). The slow starts with the swing. The 132 script cast TrundleQ
-- in the swing's place, and the damage came before the bite was seen.
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBGetSlotSpellInfo", Count = 1, Blocks = {} },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBGetUnitPosition", Count = 1, Blocks = {} },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBFaceDirection", Count = 1, Blocks = {} },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBSkipNextAutoAttack", Count = 1, Blocks = {} },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBSpellCast", Count = 1, Blocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "TrundleQSlow", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0.3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  } },
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBSpellBuffRemove", Count = 1, Blocks = {} },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBUnlockAnimation", Count = 1, Blocks = {
    { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 0, CancelAttack = false, AutoAttackSpellLevel = 1 } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Trundle_TrollSmash_buf.troy" }, Count = 1, Blocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "TrundleQ" }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "temp_trundle_q_ampedq.troy", BindObjectVar = "Owner", BoneName = "jaw", TargetObjectVar = "Owner", Flags = 0,
          EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
          UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = "Matched", Set = { EffectName = "trundle_q_trollsmash_buf.troy", BoneName = "jaw" } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AmpedQ", EffectIDVarTable = "CharVars" } },
  } },
}
