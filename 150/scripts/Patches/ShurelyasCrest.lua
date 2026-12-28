-- NOT RETAIL. Shurelya's Reverie (3.12 client text: "[client text]"): the allied minions get it too, through
-- the buff the 3.12 client has for them (Spells/ShurelyaMinionHaste.lua). Same radius and duration as the champions in the shipped script.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700,
        Flags = "AffectFriends AffectMinions ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ShurelyaMinionHaste",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
          Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
