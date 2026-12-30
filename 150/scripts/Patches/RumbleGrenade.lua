-- NOT RETAIL. RumbleGrenade (1.0.0.132 script, which still runs on 1.0.0.150) with the gameplay globals of the 1.0.0.150 release's own stub of
-- this script: SpellToggleSlot = 3. The stub ships no code, but it does set these, and the 1.0.0.132 script does not.
Patches = {
  { Global = "SpellToggleSlot", Value = 3, New = true },
  -- 3.11 to 3.13 replays: the slot waits 0.25 s for the second harpoon (115 of 115); the 132 script says 0.5.
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetSlotSpellCooldownTimeVer2", Where = { SlotNumber = 2 }, Set = { Src = 0.25 } },
}
