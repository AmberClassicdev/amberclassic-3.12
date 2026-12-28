-- NOT RETAIL. NocturneParanoia, Paranoia (R) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The cooldown put on the slot is the one of the spell data, by rank.
-- Its Spell4b clip is not locked (3.12 replays, 12 of 12).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBPlayAnimation", Where = { AnimationName = "Spell4b" }, Count = 1, Set = { Lock = false } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "NewCd" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "NewCd", DestVarTable = "NextBuffVars", DataField = "Cooldown", DataFieldByLevel = true, SpellName = "NocturneParanoia" } } },
}
