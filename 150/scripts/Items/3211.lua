-- NOT RETAIL. Spectre's Cowl (3.12). Client text of 3.12: "[client text]" It lasts until it has given back the damage taken (Riot's 3.12 replays: 19.0 damage 6.32 seconds,
-- 26.9 damage 8.98 seconds, 17.4 damage 5.81 seconds), 10 seconds at most.
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 3, DestVar = "Time", MathOp = MO_DIVIDE } },
        { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Value = 10, DestVar = "Time", MathOp = MO_MIN } },
        { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "ItemSpectreCowlRegen", DestVar = "Left" } },
        { Function = BBIf, Params = { Src1Var = "Time", Src2Var = "Left", CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemSpectreCowlRegen",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
