-- NOT RETAIL. SoulsightLantern, Trap Detection of The Lightbringer and Hextech Sweeper (3.12 client text: "Nearby stealthed enemy traps are
-- revealed"): Shaco's boxes and Teemo's mushrooms, never a champion (wiki, 2013). The radius is the one of the Oracle potions the wiki
-- compares it with: 600 in Riot's 3.12 replays.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastLook",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 600,
        Flags = "AffectEnemies AffectMinions AffectUntargetable ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Skin" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Trap", SrcValue = false } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = "ShacoBox", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Trap", SrcValue = true } },
      } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = "TeemoMushroom", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Trap", SrcValue = true } },
      } },
      { Function = BBIf, Params = { Src1Var = "Trap", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Unit", Duration = 0.75,
            SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Unit", RevealSteath = true, BubbleIDVar = "Seen" } },
      } },
    } },
  } },
}
