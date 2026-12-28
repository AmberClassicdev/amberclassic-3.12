-- NOT RETAIL. Mastery 633, Veteran's Scars (3.12). The 3.12 release ships this script without code. Client text, point by point: "+30
--   Health".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncMaxHealth, Params = { TargetVar = "Owner", Delta = 30, IncCurrentHealth = false } },
}
