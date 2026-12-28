-- NOT RETAIL. SummonerRevive (1.0.0.132 script) at its 3.12 rules. Patch notes V1.0.0.152, Summoner Spells: "Now always increases your
--   movement speed after reviving", and the mastery "now grants bonus health after reviving instead of a temporary speed boost". The notes
--   name Summoner's Resolve; the 3.12 client text gives it to Summoner's Insight (mastery 711: "[client text]"), which is followed here. The 3.12 release names the buff SummonerReviveMarker. The tooltip's third number
--   is the speed: 125, the 1.0.0.132 script's own figure. No replay shows the spell.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "defensiveMastery" }, Blocks = {
      { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "MoveSpeedMod", SrcValue = 1.25 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "SummonerReviveSpeedBoost", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 12, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
    } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ReviveMarker" }, Blocks = {
      { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = "Matched", Set = { BuffName = "SummonerReviveMarker" } },
      } },
    } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "ReviveSpeed", SrcValue = 125 } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ReviveSpeed", Index = 3, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  } },
}
