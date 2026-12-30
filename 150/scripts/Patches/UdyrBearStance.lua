-- NOT RETAIL. UdyrBearStance (1.0.0.132 script): the stance's character layer replaces the layer of the stance before it. Riot's server
-- sends PopCharacterData with the previous stance's id just before every ChangeCharacterData of a stance (119 pops for 120 pushes in the one
-- replay that has Udyr, 1.0.0.152 93c230fb; no replay of 1.0.0.150 or 151 has him, and the notes of 151 and 152 list no change for him).
-- The 132 script pushes and never pops. The 150 server's own blocks are not in the client: the id kept in CharVars is a choice.
-- Bear Stance in 3.12: the speed lasts 2/2.25/2.5/2.75/3 seconds (Effect2, patch notes V3.5; 2.25 at rank 2 in a 3.12 replay); the stance is a buff of type 2 there.
-- 3.11 (37f85301): Spirit Guard Udyr swings UdyrSpiritBearAttack (extra 5) when the attack will stun, 48 times, and UdyrBearAttack otherwise.
-- The run of the stance is CharScriptUdyr's (2.25 to 2.5 s, not the whole buff), and his idle is never replaced (3.11 and 3.12 replays, 330 casts).
-- 3.11: at rank 5 both attacks take their Ult name in the same slots (11 and 19), and the special one's sound starts with the swing.
-- Cast again in the stance, it is replaced, not renewed: layer made again (26 of 26, see UdyrPhoenixStance).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBOverrideAnimation", Where = { ToOverrideAnim = "Idle1" }, Count = 1, Blocks = {} },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBOverrideAnimation", Where = { ToOverrideAnim = "Run" }, Count = 1, Blocks = {} },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBPushCharacterData", Where = { SkinName = "Udyr" }, Count = 1, Blocks = {
      { Function = BBPopCharacterData, Params = { TargetVar = "Owner", IDVar = "StanceLayer150", IDVarTable = "CharVars" } },
      { Function = "Matched" },
      { Function = BBSetVarInTable, Params = { DestVar = "StanceLayer150", DestVarTable = "CharVars", SrcVar = "CasterID", SrcVarTable = "InstanceVars" } },
    } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "UdyrBearActivation" }, Count = 1, Set = { DurationByLevel = { 2, 2.25, 2.5, 2.75, 3 } } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Aura }, Count = 1, Set = { BuffType = BUFF_CombatEnchancer, BuffAddType = BUFF_REPLACE_EXISTING } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "SpiritLevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBIf, Params = { Src1Var = "SpiritLevel", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 3, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrBearAttackUlt", TargetVar = "Owner" } }, { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrSpiritBearAttackUlt", TargetVar = "Owner" } } } },
      { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 3, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrBearAttack", TargetVar = "Owner" } }, { Function = BBSetSpell, Params = { SlotNumber = 5, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrSpiritBearAttack", TargetVar = "Owner" } } } },
    } },
  } },
  { Global = "BuffOnPreAttackBuildingBlocks", New = true, Value = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAutoAttack, Params = { SpellSlot = 3, SlotType = ExtraSlots, OwnerVar = "Owner", AutoAttackSpellLevel = 1, CancelAttack = false } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "UdyrBearStunCheck" }, SubBlocks = { { Function = BBOverrideAutoAttack, Params = { SpellSlot = 5, SlotType = ExtraSlots, OwnerVar = "Owner", AutoAttackSpellLevel = 1, CancelAttack = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spiritguard_audio_bearstunattack.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
        } },
      } },
    } },
  } },
}
