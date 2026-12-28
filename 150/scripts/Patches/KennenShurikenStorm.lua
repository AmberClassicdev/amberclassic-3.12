-- NOT RETAIL. Slicing Maelstrom (1.0.0.132 script). The third bolt on a champion marks him for 5 s so that no other one takes him, then the line
-- that spaces the bolts replaced this mark with the usual 0.5 s one: a champion alone in the storm took a bolt until it ended. The 3.12 tooltip
-- says "[client text]", and no champion takes more than three of its bolts in the replays (18 storms, three of
-- them in a row on a lone champion at most). The 0.5 s mark is now only for the first two bolts.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "KennenShurikenNOCAST", Duration = 0.5 }, Count = 3, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Count", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = "Matched" },
    } },
  } },
}
