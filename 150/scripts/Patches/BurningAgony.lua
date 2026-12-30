-- NOT RETAIL. BurningAgony, Dr. Mundo's W (1.0.0.132 script) with three later changes. Its damage and crowd control reduction numbers are rows
-- of BbScriptOverrides.Line150.AtoI.cs.
-- 1. Patch notes 1.0.0.139: "Now has a short cooldown upon activation to avoid accidental disabling." Riot's 1.0.0.150 server sends a
--    SetCooldown of 0.5 s for the slot with the cast that turns it on (150/replays: 97 of the 143 casts that add the buff, none of the 126
--    that remove it; the cast's own cooldown is 0 when turning on and the record's 4 s when turning off, as the 132 script already does).
-- 2. Tenacity, patch notes V3.01: 10/15/20/25/30% (3.12 tooltip; 0.1 in the replays), a stat the shared rule of APBonusDamageToTowers.lua reads.
-- 3. Patch notes 1.0.0.142: "Burning Agony can now be turned off at low amounts of health." The 132 script refuses the cast under the
--    health cost whether the spell is on or off. How Riot wrote the change is not known; here the cast is allowed while the buff is on.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Blocks = {
    { Function = "Matched" },
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
        SlotNumber = 1, Src = 0.5, BroadcastEvent = false } },
  } },
  { Global = "BuffOnAllowAddBuildingBlocks", Value = {} },
  { Global = "BuffOnUpdateStatsBuildingBlocks", New = true, Value = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBSetVarInTable, Params = { DestVar = "Tenacity", SrcValueByLevel = { 0.1, 0.15, 0.2, 0.25, 0.3 } } },
    { Function = BBIncStat, Params = { Stat = IncPercentHardnessMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Tenacity" } },
  } },
  { Global = "CanCastBuildingBlocks", Append = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "BurningAgony" }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = true } },
    } },
  } },
}
