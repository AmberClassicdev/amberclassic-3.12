-- NOT RETAIL. CharScriptMalphite (1.0.0.132 script) at 3.12.
-- Ground Slam's tooltip (3.12): @f2@ is its 0.2 ability power.
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) as this wait began (MalphiteShieldBeenHit, renewed by each hit, which no client is sent): 889 times in 2 games, the end 10 s later.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SlamAP" } },
    { Function = BBMath, Params = { Src1Var = "SlamAP", Src1Value = 0, Src2Value = 0.2, DestVar = "SlamAP", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "SlamAP", Index = 2, SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
  { Global = "CharOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MalphiteShieldBeenHit" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "MalphiteShieldBeenHit", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
