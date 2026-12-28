-- NOT RETAIL. AbyssalScepterAura (1.0.0.132 buff script: leaves at 1000 from the holder) at the range of Patches/3001.lua. Patch notes
-- V1.0.0.146, Items, Abyssal Scepter: "Aura range reduced to 600 from 1000." In 3.12 the record of the item (EffectRadius) says 700.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIf", Where = { Src1Var = "dist" }, Set = { Value2 = 700 } },
}
