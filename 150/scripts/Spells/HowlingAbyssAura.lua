-- NOT RETAIL, Reconstruction (3.12, Howling Abyss): the client ships Spells/HowlingAbyssAura.luaobj with its tooltip globals only (BuffName
-- HowlingAbyssAura, MurderBridgeAura.dds, PersistsThroughDeath). Its tooltip (fontconfig_en_US.txt, game_buff_tooltip_HowlingAbyssAura) names the three
-- effects of the Proving Grounds Aura it replaced: increased mana regeneration, passive experience and 20% reduced healing.
-- The heal factor is written as in ARAMPassiveBonuses.lua; the experience is the map's own (LEVELS/Map12/Constants.var ai_AmbientXPAmount), paid by the
-- engine. The mana regeneration is measured: in Riot's 3.11 ARAM replays (three matches, 26 champions with mana, levels and maximum mana unlike) the shown
-- rate rises by 0.00313 of the maximum mana a second the moment the aura comes, one second in, and follows the maximum from then on; the champions on
-- energy gain none. No ARAM replay of 3.12 is at hand; the V3.12 notes name no change of the aura.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.00313, DestVar = "ManaRegen", MathOp = MO_MULTIPLY } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", DeltaVar = "ManaRegen", Delta = 0 } },
}
BuffOnHealBuildingBlocks = {
  {
    Function = BBIf,
    Params = { Src1Var = "Health", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL },
    SubBlocks = {
      {
        Function = BBMath,
        Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 0.8, DestVar = "EffectiveHeal", MathOp = MO_MULTIPLY },
      },
      { Function = BBSetReturnValue, Params = { SrcVar = "EffectiveHeal" } },
    },
  },
}
