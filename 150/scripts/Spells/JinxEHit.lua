-- NOT RETAIL: written for Amberline (150/scripts/README.md). A chomper lands (0.36 s after the cast, six games of 3.12): the trap, for 5 s.
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "There" } },
  { Function = BBSpawnMinion, Params = { Name = "Cupcake Trap", Skin = "JinxMine", AiScript = "idle.lua", PosVar = "There",
      Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true, MagicImmune = true,
      IgnoreCollision = true, Placemarker = true, VisibilitySize = 10, DestVar = "Trap", GoldRedirectTargetVar = "Owner" } },
  { Function = BBSetStatus, Params = { TargetVar = "Trap", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Trap", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", DestVarTable = "NextBuffVars", SrcVar = "Level" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Trap", AttackerVar = "Attacker", BuffName = "JinxEMine",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
