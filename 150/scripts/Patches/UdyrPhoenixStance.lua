-- NOT RETAIL. UdyrPhoenixStance (1.0.0.132 script): the stance's character layer replaces the layer of the stance before it. Riot's server
-- sends PopCharacterData with the previous stance's id just before every ChangeCharacterData of a stance (119 pops for 120 pushes in the one
-- replay that has Udyr, 1.0.0.152 93c230fb; no replay of 1.0.0.150 or 151 has him, and the notes of 151 and 152 list no change for him).
-- The 132 script pushes and never pops. The 150 server's own blocks are not in the client: the id kept in CharVars is a choice.
-- Phoenix Stance in 3.12 (patch notes V3.5): the first attack breathes fire, then every third one. 3.12 replay: Riot counts it on the stance's buff
-- (type 26, a counter: 3 at the cast, 1 after the breath, then one more per attack). The count stays in CharVars, the counter shows it. See UdyrPhoenixAttack.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): four wings replace the pelt, the activation replaces PhoenixStance.
-- 3.11 (37f85301): Spirit Guard Udyr swings UdyrSpiritPhoenixAttack (extra 6) when the attack will breathe, UdyrPhoenixAttack otherwise.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBPushCharacterData", Where = { SkinName = "UdyrPhoenix" }, Count = 1, Blocks = {
      { Function = BBPopCharacterData, Params = { TargetVar = "Owner", IDVar = "StanceLayer150", IDVarTable = "CharVars" } },
      { Function = "Matched" },
      { Function = BBSetVarInTable, Params = { DestVar = "StanceLayer150", DestVarTable = "CharVars", SrcVar = "CasterID", SrcVarTable = "InstanceVars" } },
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Count" }, Count = 1, Set = { SrcValue = 3 } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Aura }, Count = 1, Set = { BuffType = BUFF_AmmoStack } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "phoenixpelt.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_phoenix_wings.troy", Flags = 0, EffectIDVar = "Wing3120", EffectIDVarTable = "InstanceVars", BoneName = "L_ForeArm", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_phoenix_wings.troy", Flags = 0, EffectIDVar = "Wing3121", EffectIDVarTable = "InstanceVars", BoneName = "R_ForeArm", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_phoenix_wings.troy", Flags = 0, EffectIDVar = "Wing3122", EffectIDVarTable = "InstanceVars", BoneName = "R_BUFFBONE_GLB_HAND_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_phoenix_wings.troy", Flags = 0, EffectIDVar = "Wing3123", EffectIDVarTable = "InstanceVars", BoneName = "L_BUFFBONE_GLB_HAND_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Append = { { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "UdyrPhoenixStance", Counter = 0, CounterVar = "Count", CounterVarTable = "CharVars" } } } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Wing3120", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Wing3121", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Wing3122", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Wing3123", EffectIDVarTable = "InstanceVars" } },
  } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "PhoenixStance.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_phoenix_activation.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "BuffOnPreAttackBuildingBlocks", New = true, Value = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAutoAttack, Params = { SpellSlot = 4, SlotType = ExtraSlots, OwnerVar = "Owner", AutoAttackSpellLevel = 1, CancelAttack = false } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Count", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = { { Function = BBOverrideAutoAttack, Params = { SpellSlot = 6, SlotType = ExtraSlots, OwnerVar = "Owner", AutoAttackSpellLevel = 1, CancelAttack = false } } } },
      } },
    } },
  } },
}
