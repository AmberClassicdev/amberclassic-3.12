-- NOT RETAIL. SummonerTeleport (1.0.0.132 script) as 3.12 replays show it: the channel buff on the caster is type 2 (BUFF_CombatEnchancer),
--   and Mastermind also shortens the cooldown of a cancelled Teleport (180 seconds, 162 with three points), the third number of the
--   tooltip.
-- The channel and arrival effects are a green and red pair in 3.12 (the release preloads only those names). 3.12 replays, 43 Teleports: a
--   player gets the green one for an ally and the red one for an enemy. Riot removed the green one only; here both go when the channel ends.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Summoner_Teleport.troy" }, Set = { EffectName = "summoner_teleport_green.troy", EffectNameForOtherTeam = "summoner_teleport_red.troy" } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "summoner_teleportarrive.troy" }, Set = { EffectName = "summoner_teleportarrive_green.troy", EffectNameForOtherTeam = "summoner_teleportarrive_red.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { DurationVar = "Duration", BuffType = "BUFF_Stun" }, Set = { BuffType = BUFF_CombatEnchancer } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 180 }, Count = 3, Blocks = {
      { Function = "Matched" },
      { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src2Value = 0 } },
        { Function = BBMath, Params = { DestVar = "BaseCooldown", MathOp = MO_MULTIPLY, Src1Var = "BaseCooldown", Src1Value = 0, Src2Var = "CooldownMultiplier", Src2Value = 0 } },
      } },
    } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "CancelCooldown", SrcValue = 180 } },
    { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src2Value = 0 } },
      { Function = BBMath, Params = { DestVar = "CancelCooldown", MathOp = MO_MULTIPLY, Src1Var = "CancelCooldown", Src1Value = 0, Src2Var = "CooldownMultiplier", Src2Value = 0 } },
    } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "CancelCooldown", Index = 3, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  } },
}
