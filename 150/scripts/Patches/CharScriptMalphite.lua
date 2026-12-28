-- NOT RETAIL. CharScriptMalphite (1.0.0.132 script) adds MalphiteShieldBeenHit as BUFF_Internal; Riot's 1.0.0.150 server sent it as BUFF_CombatEnchancer (type 2, hidden byte
-- clear: 57 adds, 52 of them 10 s as here in the replays of 150/replays). A BUFF_Internal buff never reaches the 150 client (no type-0 BuffAdd2 among Riot's 276 385), so the
-- adds carry Riot's type.
-- Ground Slam's tooltip (3.12): @f2@ is its 0.2 ability power.
Patches = {
  { Global = "CharOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MalphiteShieldBeenHit" },
    Set = { BuffType = BUFF_CombatEnchancer } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SlamAP" } },
    { Function = BBMath, Params = { Src1Var = "SlamAP", Src1Value = 0, Src2Value = 0.2, DestVar = "SlamAP", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "SlamAP", Index = 2, SlotNumber = 2, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
