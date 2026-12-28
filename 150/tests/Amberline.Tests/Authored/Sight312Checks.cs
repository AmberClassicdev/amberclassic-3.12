using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>The sight some spells give their caster's team in 3.12: radius, time and place as the 3.12 replays have them (AddUnitPerceptionBubble, AddPosPerceptionBubble).</summary>
public static class Sight312Checks
{
    private static readonly (string Champion, int Slot, bool OnHero, double Radius, double Seconds, int Count, double Span)[] Casts =
    [
        ("Akali", 1, true, 400, 8.0, 1, 0),
        ("Blitzcrank", 0, false, 100, 0.6, 1, 0),
        ("Darius", 3, false, 100, 1.0, 1, 0),
        ("Elise", 2, false, 250, 2.0, 1, 0),
        ("Jayce", 2, false, 100, 4.0, 20, 712),
        ("Lux", 3, false, 400, 1.5, 11, 3155),
        ("Lux", 3, false, 250, 1.5, 1, 0),
        ("Malzahar", 0, false, 120, 1.0, 6, 592),
        ("Nautilus", 0, false, 200, 1.5, 1, 0),
        ("Nautilus", 3, false, 750, 6.0, 1, 0),
    ];

    [Check("scripting.sight-312-spells-show-what-the-replays-show")]
    public static void SpellsGiveTheirSight()
    {
        var failures = new List<string>();
        foreach (var row in Casts)
        {
            using var match = new Match(row.Champion, foeChampion: "Sivir");
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7350, 7000);
            for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = 1;
            match.Refill();
            match.Advance(0.3);
            var label = $"{row.Champion} slot {row.Slot} radius {row.Radius}";
            if (row.Champion == "Jayce") { match.Cast(3); match.Advance(1.0); }
            var seen = new Dictionary<uint, TimedVisionBubble>();
            if (!(row.OnHero ? match.Cast(row.Slot) : match.Cast(row.Slot, match.Foe))) { failures.Add($"{label}: not cast"); continue; }
            for (var step = 0; step < 60; step++)
            {
                match.Advance(1.0 / 30.0);
                foreach (var bubble in match.Runtime.World.TimedVisionBubbles.Where(bubble => Math.Abs(bubble.Radius - row.Radius) < 0.5)) seen.TryAdd(bubble.BubbleId, bubble);
            }
            if (seen.Count != row.Count) failures.Add($"{label}: {seen.Count} of {row.Count}");
            var span = seen.Values.SelectMany(a => seen.Values.Select(b => Math.Sqrt(Math.Pow(a.Position.X - b.Position.X, 2) + Math.Pow(a.Position.Z - b.Position.Z, 2)))).DefaultIfEmpty(0).Max();
            if (Math.Abs(span - row.Span) > 3) failures.Add($"{label}: {span:0} long, not {row.Span}");
            foreach (var bubble in seen.Values)
                if (bubble.Team != match.Hero.Team || Math.Abs(bubble.Remaining - row.Seconds) > 0.1) failures.Add($"{label}: {bubble.Team} {bubble.Remaining:0.00} s");
            if (match.Module.ScriptFailures.Count != 0) failures.Add($"{label}: {string.Join(" | ", match.Module.ScriptFailures.Select(failure => failure.Message))}");
        }
        TestAssert.True(failures.Count == 0, string.Join("\n", failures));
    }
}
