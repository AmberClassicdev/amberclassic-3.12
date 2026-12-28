-- NOT RETAIL. ShyvanaIDDamage, Shyvana's W in Dragon Form (1.0.0.132 script): the bonus attack damage is read on the unit that burns, not on
-- Shyvana. Patch notes V3.9: "Fixed a bug where Burnout wasn't scaling with attack damage when Shyvana was in Dragon Form."
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBGetStat", Where = { TargetVar = "Owner", DestVar = "BonusAD" }, Count = 1, Set = { TargetVar = "Attacker" } },
}
