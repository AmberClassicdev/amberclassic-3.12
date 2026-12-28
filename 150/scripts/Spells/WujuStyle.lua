-- NOT RETAIL: written for Amberline (150/scripts/README.md). Wuju Style (E), 3.12.0.258: WujuStyleSuperChargedVisual for Effect5 s. The
-- passive part is in MasterYiPassive.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 5, SpellName = "WujuStyle", LevelVar = "Level" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleVisual", ResetDuration = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleSuperChargedVisual",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
}
