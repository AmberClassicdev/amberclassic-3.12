-- NOT RETAIL. MalphiteShieldEffect (1.0.0.132 script): MalphiteShieldBeenHit lasts 10 s, not 8. Riot's 1.0.0.150 server announced 10 s (52 of 57 adds, the
-- others less than what a hit had left), and the 1.0.0.150 tooltip (game_buff_tooltip_MalphiteShield) and the wiki of 12 November 2012 say the shield
-- comes back after 10 seconds without damage. The add stays BUFF_Internal, which no client is sent: the 3.11 and 3.12 replays show his shield
-- break and come back (132 times) and never this buff.
Patches = {
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MalphiteShieldBeenHit" }, Set = { Duration = 10 } },
}
