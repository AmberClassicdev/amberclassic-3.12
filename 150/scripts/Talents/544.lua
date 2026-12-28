-- NOT RETAIL. Mastery 544, Spellsword (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: a separate magic damage just before the damage of the attack, on champions, minions, monsters, inhibitors and
--   the nexus, never on a turret (351 attacks on turrets, none). The live part is in Patches/APBonusDamageToTowers.lua, the internal buff
--   every champion carries, which already reads the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasterySpellswordAmt", SrcValue = 0.05 } },
}
