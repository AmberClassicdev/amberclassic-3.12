-- NOT RETAIL. Randuin's Omen (3.12). Client text of 3.12: "[client text]" The tooltip's @f2@ and @f3@ are the two parts of the active's duration,
-- 0.005 for each point of armor and magic resist (Riot's 3.12 replays). The active is Spells/RanduinsOmen.lua.
ItemOnBeingHitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3143, 3082},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "AttackSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.15 } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Owner", BuffName = "Cripple",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1,
                Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.1 } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Owner", BuffName = "CrippleSlow",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
                Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetArmor, Params = { TargetVar = "Owner", DestVar = "Armor" } },
  { Function = BBMath, Params = { Src1Var = "Armor", Src1Value = 0, Src2Value = 0.005, DestVar = "Armor", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Armor", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBGetSpellBlock, Params = { TargetVar = "Owner", DestVar = "Block" } },
  { Function = BBMath, Params = { Src1Var = "Block", Src1Value = 0, Src2Value = 0.005, DestVar = "Block", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Block", Index = 3, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
