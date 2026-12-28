-- NOT RETAIL. CharScriptOrderTurretNormal (1.0.0.132 script, which still runs on 1.0.0.150): the Summoner's Rift outer turret. Patch notes V1.0.0.143,
-- General: "On Summoner's Rift outer turret vision range increased to 1095 from 800." The 800 is the BubbleSize this script hands to
-- TurretBonusHealth (the turret's stealth-revealing perception bubble). 2012 wiki, Turret: "Turret's sight range is 1095 units and attack
-- range is 800 (as of 7/19/12)".
-- The turret ignores 30% of its target's armor, not the 1.0.0.132 script's 20%. Patch notes V1.0.0.139: "Turret base damage reduced but armor
-- penetration and damage to minions increased." The amount is measured: turret hits on champions in Riot replays of 1.0.0.150 and 1.0.0.151
-- match 30% (41 of 85, 999 of 1536 to 0.15%) and never 20% (0, 1), on the Rift, the Twisted Treeline and the Proving Grounds.
-- 3.12.0.258: the Rift's own damage ramp (SRTurretDamageManager in the client's preload table), the visible Magical Sight (TurretChampionDelta) and
-- OuterTurretBonus, which the buff type and the duration of TurretBonus follow (Riot: internal, eight steps, the last at 7:00; 470 s leaves the ninth out).
Patches = {
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BubbleSize", SrcValue = 800 }, Set = { SrcValue = 1095 } },
  { Global = "UpdateSelfBuffStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncPercentArmorPenetrationMod" }, Set = { Delta = 0.3 } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretDamageManager" }, Set = { BuffName = "SRTurretDamageManager" } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretChampionDelta" }, Set = { BuffType = BUFF_Aura } },
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TurretBonus" }, Set = { BuffType = BUFF_Internal, Duration = 470 }, Before = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "OuterTurretBonus", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 480.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  } },
  -- 3.12.0.258: the crystal on the turret, last in the client's preload table.
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "TurretGlowParticle", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false } },
  } },
}
