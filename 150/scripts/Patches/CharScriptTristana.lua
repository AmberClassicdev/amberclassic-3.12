-- NOT RETAIL. CharScriptTristana (1.0.0.132 script): the client is told the reach of Explosive Shot, her attack range (V1.0.0.150, see DetonatingShot).
-- Riot's 3.12 server sent it four times a second from the start of the match (two replays: 550 at level 1, then 9 more a level).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetAttackRange150, Params = { UnitVar = "Owner", DestVar = "Reach312" } },
    { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 2, Range = 0, RangeVar = "Reach312" } },
  } },
}
