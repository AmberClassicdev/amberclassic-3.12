-- NOT RETAIL. MissFortuneStrutDebuff (1.0.0.132 script) with the gameplay globals of the client's own stub of this script: NonDispellable = true. The
-- buff stays BUFF_Internal, which no client is sent: the replays of 3.11 and 3.12 never show it added (MissFortuneStrut 264 times); the one
-- recording that starts while it is on lists it with type 0.
-- 3.12 replays: each hit while the wait runs starts it again, and the passive icon's timer with it (as MissFortuneStrut.lua).
Patches = {
  { Global = "NonDispellable", Value = true, New = true },
  { Global = "BuffOnAllowAddBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneStrutDebuff" }, Count = 9, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "MissFortuneStrutDebuff", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneStrutDebuff" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "MissFortuneStrutDebuff", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
