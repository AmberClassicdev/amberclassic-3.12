-- NOT RETAIL. SummonerFlash (1.0.0.132 script) with the effects of Riot's 1.0.0.150/151 servers (1 796 Flashes of the replays).
-- * summoner_flashback.troy: two copies, where the champion leaves (the 132 script draws one, where he arrives). 1 660 of 1 796 had both; why
--   136 had one is not known (it follows neither the distance clicked nor the distance travelled).
-- * All the effects have the arrival as their target point; the 132 script gives them the champion's own point.
-- * summoner_flash.troy: one copy for both teams (every player's recording has it), and one more that the players of the blue team alone received
--   (191 of the 194 seen from there, none of the 117 seen from the purple team), whichever team the champion is on.
-- * 3.12: Patch notes V1.0.0.152, Summoner Spells: "Cooldown increased to 300 seconds from 265", "Summoner's Insight is now calculated
--   after other Flash cooldown reductions". 3.12 replays: 300 and 285 seconds; with Mastermind 288, 279, 270 and, with both, 273, 264, 255.
Patches = {
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 250 }, Set = { SrcValue = 300 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 265 }, Set = { SrcValue = 300 } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 250 }, Set = { SrcValue = 300 } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 265 }, Set = { SrcValue = 300 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetSpellToolTipVar", Where = { Index = 1 }, Before = {
      { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { DestVar = "BaseCooldown", MathOp = MO_SUBTRACT, Src1Var = "BaseCooldown", Src1Value = 0, Src2Value = 15 } },
      } },
    } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBSetReturnValue", Where = { SrcVar = "BaseCooldown" }, Before = {
      { Function = BBIf, Params = { Src1Var = "utilityMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { DestVar = "BaseCooldown", MathOp = MO_SUBTRACT, Src1Var = "BaseCooldown", Src1Value = 0, Src2Value = 15 } },
      } },
    } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "summoner_flashback.troy" }, Blocks = {
      { Function = "Matched", Set = { PosVar = "OwnerPos", TargetPosVar = "CastPos" } },
      { Function = "Matched", Set = { PosVar = "OwnerPos", TargetPosVar = "CastPos" } },
    } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "summoner_cast.troy" }, Set = { TargetPosVar = "CastPos" } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "summoner_flash.troy" }, Blocks = {
      { Function = "Matched", Set = { TargetPosVar = "CastPos" } },
      { Function = "Matched", Set = { TargetPosVar = "CastPos", SpecificTeamOnly = TEAM_ORDER } },
    } },
}
