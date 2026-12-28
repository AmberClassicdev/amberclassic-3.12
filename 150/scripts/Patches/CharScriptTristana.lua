-- NOT RETAIL. CharScriptTristana (1.0.0.132 script): the client is told the reach of Explosive Shot, her attack range (V1.0.0.150, see DetonatingShot).
-- Riot's 3.12 server sent it four times a second from the start of the match (two replays: 550 at level 1, then 9 more a level).
Patches = {
  -- DetonatingShot is hidden from the buff bar (3.12 replays, 42 of 42).
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "DetonatingShot" }, Count = 1, Set = { IsHiddenOnClient = true } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetAttackRange150, Params = { UnitVar = "Owner", DestVar = "Reach312" } },
    { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 2, Range = 0, RangeVar = "Reach312" } },
  } },
}
