using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation;
using Amberline.Simulation.Bots.Brains;
using Role = Amberline.Simulation.Bots.Brains.BrainBuilds.BuildRole;

namespace Amberline.Tests.Bots;

/// <summary>3.12: a bot buys from the recommended page the client ships for its champion and map, fitted to its role.</summary>
public static class BrainPages312Checks
{
    private static readonly (int Map, string Mode)[] Matches =
    [
        (GameMaps.Normal, GameMaps.ClassicMode), (GameMaps.TwistedTreeline2012, GameMaps.ClassicMode), (GameMaps.CrystalScar, GameMaps.DominionMode),
        (GameMaps.HowlingAbyss, GameMaps.AramMode),
    ];

    private sealed record Store(Entity Hero, CatalogShop Shop, ItemCatalog Catalog, MapItemRules Rules);

    private static Func<string, Store> At(int map, string mode)
    {
        var paths = GameDataPaths.Default.ForMap(map);
        var catalog = new ItemCatalog(paths);
        var rules = MapItemRules.Load(paths);
        return champion =>
        {
            var hero = new Entity(1, EntityKind.Hero, UnitType.Hero, Team.Order, new Position2(0.0, 0.0)) { ChampionName = champion, Inventory = Inventory.Empty() };
            return new Store(hero, new CatalogShop(catalog, hero, paths, mode, map, rules), catalog, rules);
        };
    }

    private static IEnumerable<string> Champions() => Directory.EnumerateDirectories(GameDataPaths.Default.Data("Characters"))
        .Where(folder => Directory.Exists(Path.Combine(folder, "Recommended"))).Select(folder => Path.GetFileName(folder)!).Order(StringComparer.Ordinal);

    [Check("brain.pages312-every-build-finishes")]
    public static void EveryChampionFinishesItsBuildOnEveryMap()
    {
        var wrong = new List<string>();
        var dump = Environment.GetEnvironmentVariable("AMBERLINE_BUILDS_DUMP") is { Length: > 0 } file ? new StreamWriter(file) : null;
        foreach (var (map, mode) in Matches)
        {
            var store = At(map, mode);
            foreach (var champion in Champions())
                foreach (var role in Enum.GetValues<Role>())
                {
                    if (role == Role.Support && map != GameMaps.Normal || role == Role.Jungle && map is not (GameMaps.Normal or GameMaps.TwistedTreeline2012)) continue;
                    var (hero, shop, catalog, rules) = store(champion);
                    var who = $"{champion} {role} on map {map}";
                    if (shop.Page is null) { wrong.Add($"{who}: no page"); continue; }
                    var build = BrainBuilds.Build(BrainBuilds.ClassOf(champion), shop, role, BrainBuilds.ClassOf(champion) == ChampionClass.Mage);
                    dump?.WriteLine($"{map}\t{role}\t{champion}\t{string.Join(",", BrainBuilds.Opening(BrainBuilds.ClassOf(champion), shop, role))}\t{string.Join(",", build)}");
                    var goals = BrainBuilds.Goals(build, shop);
                    if (goals.Count != 6) wrong.Add($"{who}: {goals.Count} finished items in {string.Join(",", build)}");
                    if (goals.Count(item => BrainBuilds.IsBoots(item, shop)) != 1) wrong.Add($"{who}: not one pair of boots in {string.Join(",", build)}");
                    for (var visit = 0; visit < 40; visit++)
                    {
                        hero.Gold += 700.0;
                        for (var i = 0; i < 20; i++)
                        {
                            var owned = hero.Inventory.Select(slot => slot?.ItemId ?? 0).ToList();
                            var next = BrainBuilds.Next(build, owned, hero.Gold, shop);
                            if (next == 0) break;
                            var bought = Inventory.Buy(catalog, hero.Inventory, hero.Gold, next, rules);
                            if (!bought.Ok) { wrong.Add($"{who}: {next} refused, {bought.Reason}, bag {string.Join(",", owned)}"); break; }
                            (hero.Inventory, hero.Gold) = (bought.Slots, bought.Gold);
                        }
                    }
                    var held = hero.Inventory.Take(6).Select(slot => slot?.ItemId ?? 0).ToList();
                    if (goals.Any(goal => !held.Contains(goal))) wrong.Add($"{who}: ends with {string.Join(",", held)} of {string.Join(",", build)}");
                }
        }
        dump?.Dispose();
        TestAssert.True(wrong.Count == 0, $"{wrong.Count}: {string.Join(" | ", wrong.Take(12))}");
    }

    [Check("brain.pages312-roles")]
    public static void ThePageIsFittedToTheRole()
    {
        var rift = At(GameMaps.Normal, GameMaps.ClassicMode);
        IReadOnlyList<int> Build(string champion, Role role) => BrainBuilds.Build(BrainBuilds.ClassOf(champion), rift(champion).Shop, role);
        IReadOnlyList<int> Opening(string champion, Role role) => BrainBuilds.Opening(BrainBuilds.ClassOf(champion), rift(champion).Shop, role);
        TestAssert.Equal(1039, Opening("LeeSin", Role.Jungle)[0], "a jungler opens with the Hunter's Machete");
        TestAssert.Equal(3154, Build("LeeSin", Role.Jungle)[0], "and builds the jungle item of his page, Wriggle's Lantern");
        TestAssert.Equal(3207, Build("Maokai", Role.Jungle)[0], "Maokai: the Spirit of the Ancient Golem");
        TestAssert.False(Build("LeeSin", Role.Lane).Contains(3154) || Opening("LeeSin", Role.Lane).Contains(1039), "in a lane, neither");
        TestAssert.True(Build("Mordekaiser", Role.Lane).Contains(3206), "a laner's own page keeps the Spectral Wraith it names");
        TestAssert.Equal(1056, Opening("Annie", Role.Lane)[0], "Annie opens as her page says, with a Doran's Ring");
        TestAssert.Equal(3096, Build("Soraka", Role.Support)[0], "a support opens his build with the Philosopher's Stone");
        TestAssert.True(Build("Soraka", Role.Support).Contains(2049) && Build("Soraka", Role.Support).Contains(3069), "with a Sightstone and Shurelya's Reverie");
        TestAssert.False(Build("Soraka", Role.Lane).Contains(2049), "only a support keeps the Sightstone");
    }

    [Check("brain.pages312-charged-items")]
    public static void AChargedItemIsNotBoughtTwice()
    {
        var shop = At(GameMaps.Normal, GameMaps.ClassicMode)("Ryze").Shop;
        TestAssert.Equal(0, BrainBuilds.Next([3003], [3040, 0, 0, 0, 0, 0], 5000.0, shop), "Seraph's Embrace is the Archangel's Staff");
        TestAssert.Equal(0, BrainBuilds.Next([3004], [3042, 0, 0, 0, 0, 0], 5000.0, shop), "Muramana is the Manamune");
    }
}
