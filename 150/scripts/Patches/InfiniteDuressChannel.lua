-- NOT RETAIL. InfiniteDuressChannel (1.0.0.132 script, Warwick's R): the pace of the five hits. Riot's 3.12 replays (13 casts): the hits are 0.52, 0.26,
-- 0.52 and 0.26 s apart, the first at once. With an update every 0.26 s that is an interval between 0.344 and 0.387 s: 0.36 is the choice (1.8 s of
-- suppression in five hits). The channel is 1.5 s (3.12 file; V3.7
-- notes: "Channel time reduced to 1.5 seconds from 2.1"): the cast answer adds the 0.25 s of the cast (1.75 s, 13 of 13).
-- the 3.12 file of the script sets NonDispellable.
Patches = {
  { Global = "NonDispellable", Value = true, New = true },
  { Global = "ChannelDuration", Value = 1.5 },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TimeBetweenExecutions = 0.5 }, Count = 1, Set = { TimeBetweenExecutions = 0.36 } },
}
