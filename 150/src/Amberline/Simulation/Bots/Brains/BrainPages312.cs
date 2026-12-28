// The rules that fit a page to a role are ported from the Sundial server (hosts/headless/bot_loadout.cpp, role_build; core/brain_utility.cpp,
// next_purchase), https://git.riotzed.com/RiotZed/server-public, commit f3e11706.
// Copyright (c) 2026 the Sundial authors. MIT License: see Brains/LICENSE-Sundial.txt. The pages, items and prices are the 3.12 client's own.
using System.Text.Json;

namespace Amberline.Simulation.Bots.Brains;

/// <summary>
/// A champion's recommended page of the 3.12 client for one map: what it opens with, one entry a copy, and the entries of its other blocks in
/// the page's order (essential, offensive, defensive). Both keep only what the map's shop sells, without consumables.
/// </summary>
public sealed record RecommendedPage(IReadOnlyList<int> Starting, IReadOnlyList<int> Listed)
{
    /// <summary>
    /// Reads <c>Characters/&lt;champion&gt;/Recommended/*.json</c>. The files' names vary (AnnieSR, annieDM, Map12), so the page is found by its own
    /// "map" and "mode". Null: the client ships none for them.
    /// </summary>
    public static RecommendedPage? Read(Data.GameDataPaths paths, string champion, int map, string mode, Func<int, bool> sold)
    {
        var folder = paths.Data($"Characters/{champion}/Recommended");
        if (!Directory.Exists(folder)) return null;
        foreach (var file in Directory.EnumerateFiles(folder, "*.json").Order(StringComparer.OrdinalIgnoreCase))
        {
            try
            {
                using var page = JsonDocument.Parse(File.ReadAllText(file));
                var root = page.RootElement;
                if (Text(root, "map") != map.ToString(System.Globalization.CultureInfo.InvariantCulture) ||
                    !string.Equals(Text(root, "mode"), mode, StringComparison.OrdinalIgnoreCase)) continue;
                List<int> starting = [], listed = [];
                foreach (var block in root.GetProperty("blocks").EnumerateArray())
                {
                    var type = Text(block, "type");
                    if (type.Equals("consumables", StringComparison.OrdinalIgnoreCase)) continue;
                    var opens = type.Equals("starting", StringComparison.OrdinalIgnoreCase);
                    foreach (var entry in block.GetProperty("items").EnumerateArray())
                    {
                        if (!int.TryParse(Text(entry, "id"), out var item) || !sold(item)) continue;
                        if (!opens) listed.Add(item);
                        else
                            for (var copy = int.TryParse(Text(entry, "count"), out var count) ? Math.Clamp(count, 1, 6) : 1; copy > 0; copy--) starting.Add(item);
                    }
                }
                return new RecommendedPage(starting, listed);
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or JsonException or KeyNotFoundException or InvalidOperationException)
            {
                // A page that does not read is no page.
            }
        }
        return null;
    }

    private static string Text(JsonElement of, string name) => of.TryGetProperty(name, out var value) ? value.ToString() : "";
}

public static partial class BrainBuilds
{
    private const int HuntersMachete = 1039, MadredsRazors = 3106, WrigglesLantern = 3154, GrezsLantern = 3159, SpectralWraith = 3206, AncientGolem = 3207,
        ElderLizard = 3209, Sightstone = 2049, RubySightstone = 2045, Sheen = 3057, Tear = 3070, ScarTear = 3073,
        PhilosophersStone = 3096, KagesLuckyPick = 3098, ShurelyasReverie = 3069, ShardOfTrueIce = 3092;

    /// <summary>The jungle items: a hero builds one.</summary>
    private static readonly int[] JungleItems = [WrigglesLantern, SpectralWraith, AncientGolem, ElderLizard, GrezsLantern];

    /// <summary>Under this price in all, an entry is a step toward another item, not a place to stop (Sundial's kFinished).</summary>
    private const double FinishedCost = 1900.0;

    /// <summary>What a role changes in a build.</summary>
    public enum BuildRole : byte { Lane, Jungle, Support }

    /// <summary>
    /// The build of a 3.12 page for a role. Sundial's rules (server.bot.utility.sr-builds), with what 3.12 has:
    /// <list type="bullet">
    /// <item>a jungler builds the page's own jungle item, else one by its class, first; nobody else builds one from a page that opens with a
    /// Hunter's Machete (the page of a jungler); a laner's page that names one (Mordekaiser, Vladimir) keeps it;</item>
    /// <item>a support builds one income item first and its upgrade: Kage's Lucky Pick when the page names it or its upgrade alone, else the
    /// Philosopher's Stone; only a support keeps a Sightstone;</item>
    /// <item>an entry another entry is built from is a step: it keeps its place; any other under 1900 gold in all is left out, boots, the role's
    /// own items and the Sightstones aside;</item>
    /// <item>one pair of boots, one item built from Sheen, one from the Tear of the Goddess: their passives work once;</item>
    /// <item>six finished items, the class's own list behind the page.</item>
    /// </list>
    /// </summary>
    public static IReadOnlyList<int> Build(ChampionClass c, IBrainShop shop, BuildRole role, bool abilityPower = false)
    {
        if (shop.Page is not { } page) return Build(c, shop);
        bool Sold(int item) => shop.Cost(item) is not null;
        bool Names(int item) => page.Starting.Contains(item) || page.Listed.Contains(item);
        var own = new List<int>();
        if (role == BuildRole.Jungle)
        {
            var named = page.Listed.FirstOrDefault(JungleItems.Contains);
            int[] byClass = c == ChampionClass.Tank ? [AncientGolem] : abilityPower ? [SpectralWraith] : [WrigglesLantern, GrezsLantern];
            var item = named != 0 ? named : byClass.FirstOrDefault(Sold);
            if (item != 0) own.Add(item);
        }
        else if (role == BuildRole.Support)
        {
            var kage = (Names(KagesLuckyPick) || Names(ShardOfTrueIce)) && !Names(PhilosophersStone) && !Names(ShurelyasReverie);
            own.AddRange((kage ? new[] { KagesLuckyPick, ShardOfTrueIce } : [PhilosophersStone, ShurelyasReverie]).Where(Sold));
        }
        var jungles = page.Starting.Contains(HuntersMachete);
        bool Other(int item) => !own.Contains(item) &&
            (JungleItems.Contains(item) && (role != BuildRole.Lane || jungles) ||
             role == BuildRole.Support && item is PhilosophersStone or KagesLuckyPick or ShurelyasReverie or ShardOfTrueIce ||
             item is Sightstone or RubySightstone && role != BuildRole.Support);

        // The income item opens the build, its upgrade comes third where the page does not name it.
        var entries = page.Starting.Concat(page.Listed).ToList();
        if (role == BuildRole.Support && own.Count == 2 && !page.Listed.Contains(own[1]))
            entries.Insert(page.Starting.Count + Math.Min(2, page.Listed.Count), own[1]);
        entries.InsertRange(0, role == BuildRole.Support ? own.Take(1) : own);
        // A page without boots (Jayce's) takes its class's pair second.
        if (!entries.Any(item => item != BootsOfSpeed && (IsBoots(item, shop) || shop.Components(item).Any(part => part != BootsOfSpeed && IsBoots(part, shop)))))
            entries.Insert(Math.Min(page.Starting.Count + 1, entries.Count), Candidates(c)[0]);
        entries.AddRange(Candidates(c));
        var list = new List<int>();
        foreach (var entry in entries)
        {
            // An enchanted pair is its pair: the enchantment is not worth waiting for.
            var item = shop.Components(entry) is [var pair] && pair != BootsOfSpeed && IsBoots(pair, shop) ? pair : entry;
            if (item == BootsOfSpeed || Openers.Contains(item) || Other(item) || !Sold(item) || list.Contains(item)) continue;
            list.Add(item);
        }

        var finished = new List<int>();
        foreach (var item in list)
        {
            var goal = list.FirstOrDefault(other => Uses(other, item, shop));
            // The step of a step (Sheen, toward a Lich Bane on the page) counts for the whole.
            while (goal != 0 && list.FirstOrDefault(other => Uses(other, goal, shop)) is var whole and not 0) goal = whole;
            if (goal == 0) goal = item;
            if (finished.Contains(goal) || TotalCost(goal, shop) < FinishedCost && !IsBoots(goal, shop) && !own.Contains(goal) && goal is not (Sightstone or RubySightstone)) continue;
            if (IsBoots(goal, shop) ? finished.Any(other => IsBoots(other, shop))
                : new[] { Sheen, Tear, ScarTear }.Any(part => Uses(goal, part, shop) && finished.Any(other => Uses(other, part, shop)))) continue;
            finished.Add(goal);
            if (finished.Count == 6) break;
        }
        return list.Where(item => finished.Contains(item) || finished.Any(goal => Uses(goal, item, shop))).ToList();
    }

    /// <summary>The finished items of a build: those no other item of it is built from.</summary>
    internal static IReadOnlyList<int> Goals(IReadOnlyList<int> build, IBrainShop shop) => build.Where(item => !build.Any(other => Uses(other, item, shop))).ToList();

    /// <summary>What a hero of the role opens with: a jungler the Hunter's Machete, the others their page's starting block, or, where that is a jungler's, their class's Doran's item.</summary>
    public static IReadOnlyList<int> Opening(ChampionClass c, IBrainShop shop, BuildRole role)
    {
        if (shop.Page is not { } page) return [];
        if (role == BuildRole.Jungle) return shop.Cost(HuntersMachete) is null ? page.Starting : [HuntersMachete];
        if (!page.Starting.Contains(HuntersMachete)) return page.Starting;
        return [c switch { ChampionClass.Mage or ChampionClass.Support => 1056, ChampionClass.Tank => 1054, _ => 1055 }];
    }

    /// <summary>
    /// Whether an item in the bag has done its time, so that a full bag sells it: an opening item, or a cheap basic one, that nothing left to
    /// buy is built from.
    /// </summary>
    public static bool Spent(int item, IReadOnlyList<int> build, IReadOnlyList<int> owned, IBrainShop shop) =>
        item != 0 && !IsBoots(item, shop) && !build.Contains(item) &&
        (Openers.Contains(item) || IsStarter(item, shop) || shop.Page?.Starting.Contains(item) == true) &&
        !build.Any(goal => !owned.Contains(goal) && Uses(goal, item, shop));

    /// <summary>Whether <paramref name="item"/> is built from <paramref name="part"/>, at any depth.</summary>
    private static bool Uses(int item, int part, IBrainShop shop) => AllComponents(item, shop).Contains(part);

    /// <summary>The whole price of an item, nothing owned counted (a recipe's own price and its components').</summary>
    private static double TotalCost(int item, IBrainShop shop) => shop.FullCost(item);

    /// <summary>A charged item counts as the one it was bought as: Muramana and Seraph's Embrace, the Crystal Scar's too.</summary>
    private static int Bought(int item) => item switch { 3040 => 3003, 3042 => 3004, 3043 => 3008, 3048 => 3007, _ => item };
}
