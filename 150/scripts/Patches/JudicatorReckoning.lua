-- NOT RETAIL. JudicatorReckoning, Reckoning (Q) (1.0.0.132 script) with the V3.03 changes: "Now applies a stack of Holy Fervor to the target", slow duration
-- 3 seconds from 4, stronger slow by rank. The slow (Effect2) and its duration (Effect3) are read from the spell data. The stack is the one her
-- attacks add (CharScriptKayle). Choice: it lands after the damage; no source gives the order.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MoveSpeedMod" }, Count = 1,
    Blocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent312", Effect = 2, SpellName = "JudicatorReckoning" } },
      { Function = BBMath, Params = { Src1Var = "Percent312", Src1Value = 0, Src2Value = -100, DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", MathOp = MO_DIVIDE } },
    } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 4 }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Slow312", Effect = 3, SpellName = "JudicatorReckoning" } } },
    Set = { Duration = 0, DurationVar = "Slow312" } },
  { Global = "TargetExecuteBuildingBlocks", Append = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "JudicatorHolyFervorDebuff", BuffAddType = BUFF_STACKS_AND_RENEWS,
        StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 5, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0,
        CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
