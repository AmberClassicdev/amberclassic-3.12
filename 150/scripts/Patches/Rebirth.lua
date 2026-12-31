-- NOT RETAIL. Rebirth (Anivia's passive, 1.0.0.132 script): the 240 s wait is a BUFF_Aura on Riot's 1.0.0.150/151 servers (6 of 6 adds), where the
-- 132 script adds a BUFF_CombatEnchancer.
-- 3.12 effects: the names are those the 3.12 file preloads; Blackfrost Anivia (skin 5) hatches with blackiceaniviarebirth_cas (3.12 replay).
-- In the same replay (aaa5b1e0) she plays her "Revive" clip as she hatches, and an AniviaEgg of hers spawns there and dies at once: the shell that breaks.
-- Here it dies a step later: a client is not told of a unit that comes and goes in one step.
-- The two replays of the base skin have neither.
-- 3.12 replays: Riot's server set the passive icon's timer (mPassiveCooldownEndTime and TotalTime) as this wait began: with RebirthCooldown, 240 s (4 of 4 in 2 games).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RebirthCooldown" }, Set = { BuffType = BUFF_Aura } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Rebirth_cas.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "blackiceaniviarebirth_cas.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBPlayAnimation, Params = { AnimationName = "Revive", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "ShellPos" } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 100, OffsetAngle = 0, PositionVar = "ShellFront" } },
        { Function = BBSpawnMinion, Params = { Name = "AniviaEgg", Skin = "AniviaEgg", AiScript = "idle.lua", PosVar = "ShellPos", Team = TEAM_NEUTRAL,
            TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = true, Invulnerable = false, MagicImmune = false, IgnoreCollision = false,
            Placemarker = false, VisibilitySize = 0, DestVar = "Shell", GoldRedirectTargetVar = "Owner" } },
        { Function = BBFaceDirection, Params = { TargetVar = "Shell", LocationVar = "ShellFront" } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Shell", AttackerVar = "Owner", BuffName = "AniviaEggDeathAnimationPlay", BuffAddType = BUFF_REPLACE_EXISTING,
            StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0.03,
            CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RebirthCooldown" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "RebirthCooldown", DestVar = "PassiveWait312" } },
    { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "PassiveWait312" } },
  } },
}
