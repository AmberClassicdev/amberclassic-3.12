-- NOT RETAIL. CharScriptChaosTurretNormal (1.0.0.132 script, which still runs on 1.0.0.150).
-- The turret ignores 30% of its target's armor, not the 1.0.0.132 script's 20%. Patch notes V1.0.0.139: "Turret base damage reduced but armor
-- penetration and damage to minions increased." The amount is measured: turret hits on champions in Riot replays of 1.0.0.150 and 1.0.0.151
-- match 30% (41 of 85, 999 of 1536 to 0.15%) and never 20% (0, 1), on the Rift, the Twisted Treeline and the Proving Grounds.
-- 3.12.0.258: the Rift's own damage ramp (SRTurretDamageManager in the client's preload table), the visible Magical Sight (TurretChampionDelta) and
-- the growth from 8:00 on (Riot: 30 steps), after TurretPreBonus, which the client's preload table names.
Patches = {
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncPercentArmorPenetrationMod" }, Set = { Delta = 0.3 } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretDamageManager" }, Set = { BuffName = "SRTurretDamageManager" } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretChampionDelta" }, Set = { BuffType = BUFF_Aura } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretBonus" }, Set = { BuffName = "TurretPreBonus", BuffAddType = BUFF_REPLACE_EXISTING, BuffType = BUFF_Internal, Duration = 480, TickRate = 480 }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "StartDecay", DestVarTable = "NextBuffVars", SrcValue = 1790 } },
  } },
  -- 3.12.0.258: the crystal on the turret, last in the client's preload table.
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TurretGlowParticle", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  } },
}
