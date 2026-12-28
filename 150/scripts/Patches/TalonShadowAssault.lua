-- NOT RETAIL. TalonShadowAssault (1.0.0.132 script): the burst of the cast stays where he casts, aimed at his chest (3.12 replays, 25 of 25).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "talon_ult_cas.troy" }, Count = 1,
    Set = { BindObjectVar = "Nothing", PosVar = "Owner", TargetObjectVar = "Owner", BoneName = "C_Buffbone_Glb_Chest_Loc", FacesTarget = false } },
}
