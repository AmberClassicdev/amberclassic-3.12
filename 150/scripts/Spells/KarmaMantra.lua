-- NOT RETAIL: written for Amberline (150/scripts/README.md). Mantra (R), 3.12.0.258: for 8 s her next ability has its bonus effect and Q, W
-- and E show their second icon (Riot). The ability takes the buff away. Riot = one 3.12 replay and two 3.11 replays with Karma.
SelfExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KarmaMantra",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 0,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 2 } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 1,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 2 } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 2,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 2 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_mantraactivate_stones.troy", BindObjectVar = "Owner",
      BoneName = "FishTop_spin", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Stones", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false, SendsCaster = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_mantraactivate_aura.troy", BindObjectVar = "Owner",
      BoneName = "Buffbone_Glb_Layout_Loc", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 0,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 1 } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 1,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 1 } },
  { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 2,
      SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 1 } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Stones", EffectIDVarTable = "InstanceVars" } },
}
