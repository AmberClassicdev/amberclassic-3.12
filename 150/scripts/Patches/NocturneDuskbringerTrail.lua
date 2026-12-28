-- NOT RETAIL. NocturneDuskbringerTrail, Duskbringer (Q) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The attack damage on the trail is Effect4 of NocturneDuskbringer, by rank.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BonusAD" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "BonusAD", DestVarTable = "NextBuffVars", Effect = 4, SpellName = "NocturneDuskbringer" } } },
}
