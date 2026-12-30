-- NOT RETAIL. Vilemaw's Vortex (TT_SpiderbossVortex, Data*Spell1 of TT_Spiderboss.inibin; 1.0.0.150, the new Twisted Treeline), cast by its
-- rotation (TT_ActionTimer). "Vilemaw has a powerful AoE conical pull attack" (LoL wiki, page Vilemaw, revision of 19 October 2012); "pulls all
-- units into him" (mobafire guide, January 2013). The record: a homing web (CastType 1, MissileEffect TT_spider_mis.troy, MissileSpeed 1300)
-- at one unit within CastRange 1500, the WebReel animation, ChannelDuration 1.4, the stub flags NotSingleTargetSpell and IsDamagingSpell and
-- preloads TT_SpiderbossVortexStun (whose stub preloads tt_spider_webreel_beam.troy); TT_SpiderbossVortexCaster preloads tt_spider_webreel.troy.
-- 3.12, measured in the 3.03 and 3.10 replays of the map (12 casts, 15 champions pulled, 6 games; the notes of V3.11 and V3.12 change nothing on it): cast on Vilemaw
-- itself, it reels in 0.8 s later (the cast's own delay, whatever the distance) every enemy unit around, 343 to 1130 from the centre and up to 60 degrees off
-- Vilemaw's front on both sides; nobody standing in that range was spared, and champions 1532 or more away were. So no cone, against the wiki's old page.
-- The range between 1130 and 1532 is the record's CastRange (1500). The spell deals no damage (the records hold no amount).
TargetExecuteBuildingBlocks = {
  { Function = BBGetSpellEffect, Params = { DestVar = "Range", SpellName = "TT_SpiderbossVortex", DataField = "CastRange" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tt_spider_webreel.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", BoneName = "", Flags = 0,
      FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner" } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Range",
      Flags = "AffectEnemies AffectMinions AffectHeroes ", IteratorVar = "Unit" }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "TT_SpiderbossVortexStun", BuffAddType = BUFF_REPLACE_EXISTING,
          StacksExclusive = true, BuffType = BUFF_Stun, MaxStack = 1, NumberOfStacks = 1, Duration = 0.5, BuffVarsTable = "NextBuffVars",
          TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
