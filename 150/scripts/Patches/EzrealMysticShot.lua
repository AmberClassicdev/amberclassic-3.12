-- NOT RETAIL. EzrealMysticShot (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; ezreal_bow on the bow hand, no target, when the arrow leaves; not with Pulsefire Ezreal (skin 5). 353 in the 3.12 replays.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "ezreal_bow.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_HAND_BOW", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}
