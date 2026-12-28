-- NOT RETAIL. JarvanIVDragonStrike (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; the lubu ones are those of skin 5. JarvanIVDragonStrikeSound sits on the standard and needs the skin.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "JarvanIVDragonStrikeSound" }, Count = 1, Before = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "JarvanSkin", SkinIDVarTable = "NextBuffVars" } },
  } },
}
