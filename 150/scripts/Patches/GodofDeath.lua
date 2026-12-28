-- NOT RETAIL. GodofDeath, Fury of the Sands (R) (1.0.0.132 script) with the V3.02 change: "Now increases attack range by 50 and cast range by 100 while
-- active". The attack range is Effect2, the cast range Effect4: in three 3.12 replays Wither goes from 700 to 800 and Spirit Fire from 650 to
-- 750 as the buff starts and back as it ends (21 times of 21; his flat cast range stat stays 0).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Extra312", Effect = 4, SpellName = "GodofDeath", Level = 1 } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach312", SpellName = "Wither", DataField = "CastRange" } },
      { Function = BBMath, Params = { Src1Var = "Reach312", Src2Var = "Extra312", Src1Value = 0, Src2Value = 0, DestVar = "Reach312", MathOp = MO_ADD } },
      { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 1, Range = 0, RangeVar = "Reach312" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach312", SpellName = "SpiritFire", DataField = "CastRange" } },
      { Function = BBMath, Params = { Src1Var = "Reach312", Src2Var = "Extra312", Src1Value = 0, Src2Value = 0, DestVar = "Reach312", MathOp = MO_ADD } },
      { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 2, Range = 0, RangeVar = "Reach312" } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach312", SpellName = "Wither", DataField = "CastRange" } },
      { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 1, Range = 0, RangeVar = "Reach312" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Reach312", SpellName = "SpiritFire", DataField = "CastRange" } },
      { Function = BBSetSlotRange312, Params = { OwnerVar = "Owner", SlotNumber = 2, Range = 0, RangeVar = "Reach312" } },
  } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Range312", Effect = 2, SpellName = "GodofDeath", Level = 1 } },
      { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Range312" } },
  } },
}
