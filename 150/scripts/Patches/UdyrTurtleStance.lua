-- NOT RETAIL. UdyrTurtleStance (1.0.0.132 script): the stance's character layer replaces the layer of the stance before it. Riot's server
-- sends PopCharacterData with the previous stance's id just before every ChangeCharacterData of a stance (119 pops for 120 pushes in the one
-- replay that has Udyr, 1.0.0.152 93c230fb; no replay of 1.0.0.150 or 151 has him, and the notes of 151 and 152 list no change for him).
-- The 132 script pushes and never pops. The 150 server's own blocks are not in the client: the id kept in CharVars is a choice.
-- 3.12: "Udyr can now critically strike in Turtle Stance" (patch notes V3.5).
-- 3.11 (668acfbe): the stance is life steal in the hero's own statistics, 10/12/14/16/18 %, from the pass after the cast to the next stance.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): the activation (another one at rank 5) replaces the pelt and TurtleStance.
-- 3.11 (37f85301): at rank 5 Spirit Guard Udyr swings UdyrTurtleAttackUlt from the same slot; the other skins keep UdyrTurtleAttack (668acfbe, 0648e513).
-- Cast again in the stance, it is replaced, not renewed: layer and pelt made again (36 of 36, see UdyrPhoenixStance).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Aura }, Count = 1, Set = { BuffAddType = BUFF_REPLACE_EXISTING } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBPushCharacterData", Where = { SkinName = "UdyrTurtle" }, Count = 1, Blocks = {
      { Function = BBPopCharacterData, Params = { TargetVar = "Owner", IDVar = "StanceLayer150", IDVarTable = "CharVars" } },
      { Function = "Matched" },
      { Function = BBSetVarInTable, Params = { DestVar = "StanceLayer150", DestVarTable = "CharVars", SrcVar = "CasterID", SrcVarTable = "InstanceVars" } },
    } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncFlatCritChanceMod" }, Count = 1, Blocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBSetVarInTable, Params = { DestVar = "LifeSteal312", SrcValueByLevel = { 0.1, 0.12, 0.14, 0.16, 0.18 } } },
    { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", DeltaVar = "LifeSteal312", Delta = 0 } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "turtlepelt.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBGetSlotSpellInfo, Params = { DestVar = "SpiritLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } }, { Function = BBIf, Params = { Src1Var = "SpiritLevel", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_turtle_activation_max.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } }, { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_turtle_activation.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TurtleStance.troy" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBOverrideAutoAttack", Count = 1, Before = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBGetSlotSpellInfo, Params = { DestVar = "SpiritLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } }, { Function = BBIf, Params = { Src1Var = "SpiritLevel", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrTurtleAttackUlt", TargetVar = "Owner" } } } }, { Function = BBElse, Params = {}, SubBlocks = { { Function = BBSetSpell, Params = { SlotNumber = 2, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "UdyrTurtleAttack", TargetVar = "Owner" } } } } } },
  } },
}
