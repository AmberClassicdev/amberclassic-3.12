-- NOT RETAIL. BansheesVeil (1.0.0.132 buff script) in 3.12. When the shield breaks, Riot's 3.12 replays send ItemBansheesVeilRegen for 10
-- seconds (client text: "[client text]") and 25 seconds of cooldown on the item's slot, and no BansheesVeilTimer (it is Internal in 132 too). 25 is the "25
-- seconds" without damage of the client text; Items/3102.lua starts them again. The slot is InstanceVars.ItemSlot, given by the item.
-- The shield is on the center bone in Riot's 3.12 replays.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "bansheesveil_buf.troy" }, Count = 1, Set = { BoneName = "C_BUFFBONE_GLB_CENTER_LOC" } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "BansheesVeilTimer" }, Set = { Duration = 25 }, Before = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = InventorySlots, SlotNumber = 0, SlotNumberVar = "ItemSlot", SlotNumberVarTable = "InstanceVars", Src = 25, BroadcastEvent = false } },
    } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemBansheesVeilRegen",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
