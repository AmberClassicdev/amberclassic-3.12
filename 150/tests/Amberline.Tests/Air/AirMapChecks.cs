using System.Collections;
using Amberline.Host;
using Amberline.Core;
using Amberline.Platform;
using Amberline.Server;
using RtmpSharp.IO;
using RtmpSharp.IO.AMF3;

namespace Amberline.Tests.Air;

/// <summary>
/// The maps of the custom games. AIR 3.12's own map table (AirGeneratedContent.swf, MapGeneratedData.fillMapData) and
/// its CreatePracticeGameController.createGame: Summoner's Rift (1, CLASSIC), the Howling Abyss (12, ARAM; not offered until the game server loads it), The Crystal Scar (8,
/// ODIN) and the new Twisted Treeline (10, CLASSIC, six players). The normal queue plays Summoner's Rift.
/// </summary>
public static class AirMapChecks
{
    private const string Version = AirLine.ClientVersion;

    private static readonly DateTimeOffset InsideWindow = new(2026, 10, 25, 12, 0, 0, TimeSpan.Zero);
    private static readonly DateTimeOffset OutsideWindow = new(2026, 12, 1, 12, 0, 0, TimeSpan.Zero);

    [Check("server.air-normal-queue-plays-summoners-rift-at-all-times")]
    public static void TheNormalQueuePlaysSummonersRiftInsideAndOutsideTheHarrowingWindow() =>
        RunQueueAsync().GetAwaiter().GetResult();

    /// <summary>The parts of the map list that need no account: AIR 1.70's map rows, the refusals, the launch map, the spells, All Random's config.</summary>
    [Check("server.air150-map-table-launch-and-spells", Serial = true)] // Serial: it sets which maps the host has.
    public static void TheMapTableLaunchAndSpells()
    {
        WithHostMaps([2, 6], () => TestAssert.Equal(new[] { 1, 8, 10, 12 }, PlatformStoreCalendar.OpenMapIds.ToArray(),
            "maps 1, 8, 10 and 12, the LEVELS of the 3.12 client; none of the 150 line's additions (2, 4, 6), not the Proving Grounds (7)"));
        // 3.12 line: the Howling Abyss is offered as soon as the game server loads LEVELS/Map12, not before.
        TestAssert.Equal(Amberline.Core.GameMaps.IsSupported(12), PlatformStoreCalendar.OpenMapIds.Contains(12), "the Howling Abyss follows the game server");
        TestAssert.Equal("ARAM", Amberline.Core.GameMaps.ModeOf(12), "it is played in ARAM");
        TestAssert.True(PlatformGames.IsAram(new PlatformGames.Lobby(1, "Launch", "", 1, 10) { MapId = 12, Mode = "ARAM" }), "it is an ARAM game");
        foreach (var (map, name, display, players_) in new[]
                 {
                     (1, "SummonersRift", "Summoner's Rift", 10), 
                     (12, "HowlingAbyss", "The Howling Abyss", 10),
                     (8, "CrystalScar", "The Crystal Scar", 10), (10, "TwistedTreeline", "The Twisted Treeline", 6),
                 })
        {
            var row = AirDtos.MapFor(map);
            TestAssert.Equal(name, row["name"], $"map {map}'s name is AIR 3.12's");
            TestAssert.Equal(display, row["displayName"], $"map {map}'s display name is AIR 3.12's");
            TestAssert.Equal(players_, Convert.ToInt32(row["totalPlayers"]), $"map {map}'s size is AIR 3.12's");
        }
        // 3.12.0.258 ships LEVELS Map1, Map8, Map10 and Map12 only: the 150 line's additions (the autumn and winter rifts, the old Twisted
        // Treeline) are not played.
        foreach (var map in new[] { 2, 4, 6 })
            TestAssert.False(Amberline.Core.GameMaps.IsSupported(map), $"the game server does not play map {map} (absent from the 3.12 client)");

        PlatformGames.Lobby Custom(int map, string mode) => new(1, "Launch", "", 1, 10) { MapId = map, Mode = mode };
        // 3.12: an ARAM lobby of AIR's map 7 launches on LEVELS/Map12 in that map's own mode, ARAM (GameMaps.ModeOf(12) above): no mode to pass.
        TestAssert.Equal((Amberline.Core.GameMaps.Tutorial, (string?)null), PlatformGames.LaunchMap(Custom(7, "ARAM")),
            "the game server plays it on LEVELS/Map12, in its own mode");
        TestAssert.True(PlatformGames.IsAram(Custom(7, "ARAM")), "it is an ARAM game");
        TestAssert.Equal((1, (string?)null), PlatformGames.LaunchMap(Custom(1, "CLASSIC")), "Summoner's Rift launches as itself");
        TestAssert.Equal((10, (string?)null), PlatformGames.LaunchMap(Custom(10, "CLASSIC")), "and the Twisted Treeline as map 10");
        TestAssert.True(Amberline.Core.GameMaps.IsPlayedIn(Amberline.Core.GameMaps.Tutorial, "ARAM"), "the game server plays Map3 in ARAM");
        TestAssert.Equal("ARAM", Amberline.Core.GameMaps.ClientModeOf(Amberline.Core.GameMaps.Tutorial, "ARAM"), "and tells the client ARAM");

        // Summoner spells: Barrier is in every mode (AIR 3.12 SpellGeneratedData), Smite, Teleport and Clairvoyance are not ARAM's.
        var aramSpells = AirGameDtos.SpellNamesFor(12).Values.ToHashSet(StringComparer.Ordinal);
        var riftSpells = AirGameDtos.SpellNamesFor(1).Values.ToHashSet(StringComparer.Ordinal);
        TestAssert.True(aramSpells.Contains("SummonerBarrier") && riftSpells.Contains("SummonerBarrier"), "Barrier is offered on every map");
        TestAssert.False(aramSpells.Contains("SummonerSmite") || aramSpells.Contains("SummonerTeleport") || aramSpells.Contains("SummonerClairvoyance"),
            "ARAM offers no Smite, Teleport or Clairvoyance");
        var config = AirDtos.GameTypes().Cast<AsObject>().Single(row => Convert.ToInt32(row["id"]) == AirGameDtos.AllRandomConfigId);
        TestAssert.Equal("AllRandomPickStrategy", config["pickMode"], "the config is AIR 1.70's All Random pick mode");
        TestAssert.Equal("GAME_CFG_PICK_RANDOM", config["name"], "named as its resources name it");
        TestAssert.True((bool)config["allowTrades"], "teammates may trade");
        TestAssert.Equal(63d, config["postPickTimerDuration"], "for the 60 seconds the client shows (it takes three off)");

        // NOT RETAIL (owner, 23 December 2026): the old Twisted Treeline is map 4's own tile, no longer a line of the pick-type list.
        TestAssert.Equal((Amberline.Core.GameMaps.TwistedTreeline, (string?)null), PlatformGames.LaunchMap(Custom(4, "CLASSIC")),
            "the old Twisted Treeline launches as map 4 in CLASSIC");
        TestAssert.Equal("Map4", Amberline.Data.GameDataPaths.MapFolder(Amberline.Core.GameMaps.TwistedTreeline), "from LEVELS/Map4");
        TestAssert.Equal(AirGameDtos.SpellNamesFor(10).Values.Order(StringComparer.Ordinal).ToArray(),
            AirGameDtos.SpellNamesFor(4).Values.Order(StringComparer.Ordinal).ToArray(), "with the new one's summoner spells");
        TestAssert.False(AirDtos.GameTypes().Cast<AsObject>().Any(row => ((string)row["pickMode"]).Contains("Treeline", StringComparison.Ordinal)),
            "no pick type names a map");
    }

    [Check("server.air312-custom-game-maps-are-1-8-10", Serial = true)] // Serial: it sets which maps the host has.
    public static void TheCustomGameMapsAreAir170s() => WithHostMaps([], () => RunOfferAsync().GetAwaiter().GetResult());

    private static void WithHostMaps(int[] maps, Action run)
    {
        var before = RiftScenesDownload.HasMap;
        RiftScenesDownload.HasMap = maps.Contains;
        try { run(); }
        finally { RiftScenesDownload.HasMap = before; }
    }

    private static async Task RunOfferAsync()
    {
        var root = TemporaryDirectory("league-air150-maps");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = NonLaunchingManager(root);
            var games = new PlatformGames(accounts, manager, "127.0.0.1", new MovableClock(OutsideWindow));
            var sessions = new PlatformSessions(accounts);
            var rpc = new PlatformServices(accounts, sessions, games);
            var players = Enumerable.Range(1, 6).Select(index =>
                accounts.RegisterPublic("maps" + index, "testing-password", "Maps " + index)).ToArray();
            Login(sessions, "first", players[0]);

            TestAssert.Equal(new[] { 1, 8, 10, 12 }, MapIds(rpc), "getGameMapSet offers Summoner's Rift, The Crystal Scar, the Twisted Treeline and the Howling Abyss (3.12 LEVELS)");
            TestAssert.Equal(new[] { 1, 8, 10, 12 }, PlatformStoreCalendar.OpenMapIds.ToArray(), "and so does gameMapEnabledDTOList");
            TestAssert.Throws<ArgumentException>(() => ServerOptions.Parse(["--map-id", "5"]), "--map-id 5 is refused");
            TestAssert.Throws<ArgumentException>(() => ServerOptions.Parse(["--map-id", "4"]), "--map-id 4, the old Twisted Treeline (absent from the 3.12 client), is refused");
            foreach (var map in new[] { 2, 3, 4, 6, 7 })
                TestAssert.Throws<ArgumentException>(() => games.Create(players[1], "Refused " + map, "", map, 2, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE"),
                    $"map {map} is not offered");

            // NOT RETAIL (RosterLimits): sixteen slots at most on every map, bots included (PG-0037, "maximum of {0} players").
            foreach (var map in new[] { 1, 8, 10, 12 })
            {
                var seventeen = Fault(() => games.Create(players[1], "Too Many " + map, "", map, 17, AirGameDtos.BlindPickConfigId, GameMaps.ModeOf(map), "NONE"));
                TestAssert.Equal("PG-0037", seventeen.ErrorCode, $"map {map}: a seventeenth slot is refused as too many slots");
                TestAssert.Equal((object)16, seventeen.SubstitutionArguments[0], "the refusal names the sixteen-player maximum");
            }
            TestAssert.Equal(10, MapIdOf((AsObject)games.Create(players[3], "Sixteen Slot Treeline", "", 10, 16, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE")),
                "sixteen slots on the Twisted Treeline");
            var treeline = (AsObject)games.Create(players[2], "Six Slot Treeline", "", 10, 6, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE");
            TestAssert.Equal(10, MapIdOf(treeline), "a lobby on the Twisted Treeline reports map 10");
            TestAssert.Equal("CLASSIC", GameModeOf(treeline), "in CLASSIC");
            TestAssert.Equal(10, Convert.ToInt32(((AsObject)Searched(games, treeline)["gameMap"])["mapId"]), "the lobby search names map 10");

        }
        finally
        {
            DeleteDirectory(root);
        }
    }

    [Check("server.air150-all-random-draws-every-champion-then-trades")]
    public static void AllRandomDrawsEveryChampion() => RunAllRandomAsync().GetAwaiter().GetResult();

    // All Random (GameTypeConfig PICK_MODE_ALL_RANDOM, GAME_CFG_PICK_RANDOM): offered in custom games; champion selection starts with every
    // seat's champion drawn and locked, none twice, and goes straight to the trade phase.
    private static async Task RunAllRandomAsync()
    {
        var root = TemporaryDirectory("league-air150-all-random");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = NonLaunchingManager(root);
            var clock = new MovableClock(OutsideWindow);
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock);
            games.Push = (_, _) => { };
            var owner = accounts.RegisterPublic("random1", "testing-password", "Random 1");
            var lobby = (AsObject)games.Create(owner, "All Random", "", 1, 10, AirGameDtos.AllRandomConfigId, "CLASSIC", "NONE");
            foreach (var (bot, team) in new[] { (1, Amberline.Core.Team.Order), (63, Amberline.Core.Team.Chaos) }) games.AddBot(owner.Id, bot, team, 0);
            lobby = (AsObject)games.Get(owner.Id, Convert.ToInt32(lobby["id"]));
            var started = (AsObject)games.Start(owner.Id, Convert.ToInt32(lobby["id"]), Convert.ToInt64(lobby["optimisticLock"]));
            TestAssert.Equal("POST_CHAMP_SELECT", started["gameState"], "All Random goes straight to the trades");
            var selections = ((IEnumerable)started["playerChampionSelections"]).Cast<AsObject>().Select(row => Convert.ToInt32(row["championId"])).ToArray();
            TestAssert.True(selections.Length >= 3 && selections.All(id => id > 0), $"every seat's champion is drawn ({string.Join(",", selections)})");
            TestAssert.Equal(selections.Length, selections.Distinct().Count(), "no champion is drawn twice");
            var champions = selections;
            TestAssert.Throws<Exception>(() => games.Pick(owner.Id, champions[0]), "no pick is taken in All Random");

            // The trade phase lasts as long as the client is told, and the game starts at its end.
            bool Launched() => Directory.Exists(Path.Combine(root, "games")) &&
                Directory.EnumerateFiles(Path.Combine(root, "games"), "roster.json", SearchOption.AllDirectories).Any();
            clock.Now = clock.Now.AddSeconds(PlatformGames.AllRandomPostPickServerSeconds - 1);
            games.Tick();
            TestAssert.False(Launched(), "a second before the end the trades are still open");
            clock.Now = clock.Now.AddSeconds(1);
            games.Tick();
            TestAssert.True(Launched(), "the game starts when the trades end");
        }
        finally
        {
            DeleteDirectory(root);
        }
    }

    [Check("server.air-dominion-map-offered-and-created-only-with-odin", Serial = true)] // Serial: it sets which maps the host has.
    public static void TheCrystalScarIsOfferedAndCreatableOnlyInOdinMode() =>
        WithHostMaps([], () => RunDominionAsync().GetAwaiter().GetResult());

    // Batch 443 (owner decision, 28 October 2026: Dominion for custom games only, no bots at first): The Crystal Scar (LEVELS/Map8) is
    // offered and created only in its own mode, ODIN (AIR GameMode.DOMINION). Summoner's Rift and the Twisted Treeline stay CLASSIC and refuse ODIN.
    private static async Task RunDominionAsync()
    {
        var root = TemporaryDirectory("league-air-dominion-map");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = NonLaunchingManager(root);
            var clock = new MovableClock(InsideWindow);
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock);
            var sessions = new PlatformSessions(accounts);
            var rpc = new PlatformServices(accounts, sessions, games);
            var players = Enumerable.Range(1, 6).Select(index =>
                accounts.RegisterPublic("dominion" + index, "testing-password", "Odin " + index)).ToArray();
            Login(sessions, "first", players[0]);

            TestAssert.Equal(new[] { 1, 8, 10, 12 }, MapIds(rpc), "the client is offered The Crystal Scar in custom games (3.12 LEVELS: 1, 8, 10, 12)");
            var lobby = games.Create(players[0], "Crystal Scar", "", 8, 2, AirGameDtos.BlindPickConfigId, "ODIN", "NONE");
            TestAssert.Equal(8, MapIdOf(lobby), "a lobby on The Crystal Scar reports map 8");
            TestAssert.Equal("ODIN", GameModeOf(lobby), "its game DTO reports the Dominion mode");
            TestAssert.Equal("CLASSIC", GameModeOf(games.Create(players[1], "Summoners Odin", "", 1, 2, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE")),
                "Summoner's Rift stays CLASSIC");
            TestAssert.Throws<ArgumentException>(() =>
                games.Create(players[2], "Crystal Classic", "", 8, 2, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE"),
                "The Crystal Scar is refused in CLASSIC");
            TestAssert.Throws<ArgumentException>(() =>
                games.Create(players[3], "Summoners Odin Refused", "", 1, 2, AirGameDtos.BlindPickConfigId, "ODIN", "NONE"),
                "Summoner's Rift is refused in ODIN");
            TestAssert.Throws<ArgumentException>(() =>
                games.Create(players[4], "Treeline Odin Refused", "", 10, 2, AirGameDtos.BlindPickConfigId, "ODIN", "NONE"),
                "the Twisted Treeline is refused in ODIN");
        }
        finally
        {
            DeleteDirectory(root);
        }
    }

    private static async Task RunQueueAsync()
    {
        var root = TemporaryDirectory("league-air-queue-rift");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = NonLaunchingManager(root);
            var clock = new MovableClock(InsideWindow);
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock);
            var current = new Dictionary<string, long>();
            games.AccountForConnection = connection => current.GetValueOrDefault(connection);

            TestAssert.Equal(1, MatchedMapId(accounts, games, current, "inside"),
                "the normal queue plays Summoner's Rift inside the Harrowing window");
            clock.Now = OutsideWindow;
            TestAssert.Equal(1, MatchedMapId(accounts, games, current, "outside"),
                "the normal queue plays Summoner's Rift outside the Harrowing window");
        }
        finally
        {
            DeleteDirectory(root);
        }
    }

    // Ten solo players queue for the normal queue; the matched game reports the map the queue chose for it.
    private static int MatchedMapId(PlatformAccounts accounts, PlatformGames games, Dictionary<string, long> current, string round)
    {
        var players = Enumerable.Range(0, 10).Select(index =>
            accounts.RegisterPublic(round + index, "testing-password", "Queue " + round + " " + index)).ToArray();
        var connections = players.Select((_, index) => round + "-" + index).ToArray();
        for (var index = 0; index < players.Length; index++)
        {
            current[connections[index]] = players[index].Id;
            _ = games.AttachQueue(players[index], connections[index], [2]);
            if (index < players.Length - 1) games.ConfirmQueueReply(connections[index]);
        }
        games.Tick();
        games.ConfirmQueueReply(connections[^1]);
        games.Tick();
        return Convert.ToInt32(((AsObject)games.Current(players[0].Id)!)["mapId"]);
    }

    private static int MapIdOf(object lobby) => Convert.ToInt32(((AsObject)lobby)["mapId"]);

    // The lobby's row in the browser's search result (PlatformGames.List, PracticeGameSearchResult).
    private static AsObject Searched(PlatformGames games, AsObject lobby) =>
        ((ArrayCollection)games.List()).Cast<AsObject>().Single(row => Convert.ToInt32(row["id"]) == Convert.ToInt32(lobby["id"]));

    private static string GameModeOf(object lobby) => (string)((AsObject)lobby)["gameMode"];

    // The game-map set the stock client reads (gameMapService.getGameMapSet), in the order the Platform lists it.
    private static int[] MapIds(PlatformServices rpc) =>
        ((IEnumerable)rpc.Route("first", "gameMapService", "getGameMapSet", [])!).Cast<AsObject>()
            .Select(map => Convert.ToInt32(map["gameMapId"])).ToArray();

    private static AirFault Fault(Action action)
    {
        try { action(); }
        catch (AirFault fault) { return fault; }
        throw new InvalidOperationException("The call was expected to be refused with a typed platform exception.");
    }

    private static void Login(PlatformSessions sessions, string connection, PlatformAccount account)
    {
        var session = sessions.Login(connection, account.Username, sessions.IssueTicket(account), Version);
        TestAssert.True(sessions.AuthenticateChannel(connection, account.Username, session.Token));
    }

    // The placeholder executable never starts: only the lobby, the queue and the map list matter here.
    private static GameManager NonLaunchingManager(string root)
    {
        var executable = Path.Combine(root, "server-placeholder.exe");
        Directory.CreateDirectory(Path.Combine(root, "game-data"));
        File.WriteAllBytes(executable, []);
        using var listener = new System.Net.Sockets.TcpListener(System.Net.IPAddress.Loopback, 0);
        listener.Start();
        var port = ((System.Net.IPEndPoint)listener.LocalEndpoint).Port;
        return new GameManager(new HostSettings(Path.Combine(root, "game-data"), executable,
            FirstGamePort: port, MaxGames: 1, BindAddress: "127.0.0.1"), Path.Combine(root, "games"));
    }

    private static string TemporaryDirectory(string prefix)
    {
        var path = Path.Combine(Path.GetTempPath(), $"{prefix}-{Guid.NewGuid():N}");
        Directory.CreateDirectory(path);
        return path;
    }

    private static void DeleteDirectory(string path)
    {
        try { Directory.Delete(path, recursive: true); }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }

    private sealed class MovableClock(DateTimeOffset start) : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = start;
        public override DateTimeOffset GetUtcNow() => Now;
    }
}
