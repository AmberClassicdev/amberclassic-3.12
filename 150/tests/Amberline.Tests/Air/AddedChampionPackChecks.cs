using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Amberline.AirCompanion;
using Amberline.Core;
using Amberline.Data;
using Amberline.Platform;
using RtmpSharp.IO;
using RtmpSharp.IO.AMF3;
using static Amberline.Tests.Air.AirQueueChecks;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL: the added champion's files (<see cref="AddedChampionPack"/>) and the games she may enter: only those whose players all have them.</summary>
public static class AddedChampionPackChecks
{
    private const string Catalog = "assets/swfs/AirGeneratedContent.swf", Sound = "DATA/Sounds/FMOD/LoL_Audio_fr_FR.fev";

    [Check("air.added-champion-pack-is-applied-and-put-back")]
    public static void Applies()
    {
        var root = TemporaryDirectory("added-champion");
        try
        {
            var (game, air) = (Path.Combine(root, "game"), Path.Combine(root, "air"));
            var menu = Path.Combine(game, "DATA", "Menu", "fontconfig_fr_FR.txt");
            Write(menu, "tr \"a\" = \"1\"");
            Write(Path.Combine(game, Sound), "stock sound");
            Write(Path.Combine(air, Catalog), "stock catalog");
            var zip = Path.Combine(root, "pack.zip");
            Pack(zip, AddedChampionPack.Version);
            var log = new List<string>();

            TestAssert.False(AddedChampionPack.Installed(game, air), "nothing is there at first");
            TestAssert.False(AddedChampionPack.Apply(game, air, log.Add), "without the zip nothing is applied");
            TestAssert.True(AddedChampionPack.Apply(zip, game, air, log.Add), "the pack is applied: " + string.Join(" | ", log));
            TestAssert.Equal("body", File.ReadAllText(Path.Combine(game, "DATA/Characters/OldKarma/OldKarma.inibin")), "her files are in the game");
            TestAssert.Equal("new sound", File.ReadAllText(Path.Combine(game, Sound)), "the client's own sound file is replaced");
            TestAssert.Equal("new catalog", File.ReadAllText(Path.Combine(air, Catalog)), "and AIR's champion table");
            TestAssert.False(File.Exists(Path.Combine(game, "DATA/Sounds/FMOD/LoL_Audio_de_DE.fev")), "a language that is not on the PC is not added");
            const string texts = "tr \"a\" = \"1\"\r\ntr \"b\" = \"é\"\r\n";
            TestAssert.Equal(texts, File.ReadAllText(menu), "only the missing lines are added to the texts");

            // A language pack put its own file back: the next start changes that one file.
            Write(Path.Combine(game, Sound), "stock sound");
            var body = File.GetLastWriteTimeUtc(Path.Combine(game, "DATA/Characters/OldKarma/OldKarma.inibin"));
            TestAssert.True(AddedChampionPack.Apply(zip, game, air, log.Add), "a second start");
            TestAssert.Equal("new sound", File.ReadAllText(Path.Combine(game, Sound)), "the sound file is put back");
            TestAssert.Equal(body, File.GetLastWriteTimeUtc(Path.Combine(game, "DATA/Characters/OldKarma/OldKarma.inibin")), "the others are not written again");
            TestAssert.Equal(texts, File.ReadAllText(menu), "the texts are not added twice");

            // Somebody's own sound file stays; an unknown champion table means that this AIR client cannot show her.
            Write(Path.Combine(game, Sound), "my sound");
            TestAssert.True(AddedChampionPack.Apply(zip, game, air, log.Add), "an own sound file does not stop her");
            TestAssert.Equal("my sound", File.ReadAllText(Path.Combine(game, Sound)), "and is left alone");
            Write(Path.Combine(air, Catalog), "another client");
            TestAssert.False(AddedChampionPack.Apply(zip, game, air, log.Add), "an unknown champion table");
            TestAssert.False(AddedChampionPack.Installed(game, air), "is not taken for an installed pack");
            TestAssert.Equal("another client", File.ReadAllText(Path.Combine(air, Catalog)), "and is left alone");

            Write(Path.Combine(air, Catalog), "stock catalog");
            Pack(zip, "0");
            TestAssert.False(AddedChampionPack.Apply(zip, game, air, log.Add), "a pack of another version is refused");
            Pack(zip, AddedChampionPack.Version, "../out.txt");
            TestAssert.False(AddedChampionPack.Apply(zip, game, air, log.Add), "a path that leaves the folder is refused");
            TestAssert.False(File.Exists(Path.Combine(root, "out.txt")), "and written nowhere");
            TestAssert.False(Directory.EnumerateFiles(root, "*.tmp", SearchOption.AllDirectories).Any(), "no temporary file is left");
        }
        finally { Directory.Delete(root, true); }
    }

    [Check("server.added-champion-files-are-reported-by-the-tunnel")]
    public static void Reported()
    {
        TestAssert.Equal(AirRemoteTunnel.AddedChampionsHeader, AirRemoteProxy.AddedChampionsHeader, "the player tool sends the header the platform reads");
        var root = TemporaryDirectory("added-champion-session");
        try
        {
            using var accounts = new PlatformAccounts(root);
            var sessions = new PlatformSessions(accounts);
            var player = accounts.RegisterPublic("addedplayer", "testing-password", "addedplayer");
            PlatformSessions.Session Login(string connection, bool has)
            {
                sessions.ObserveAddedChampions(connection, has);
                var session = sessions.Login(connection, player.Username, sessions.IssueTicket(player), AirLine.ClientVersion);
                sessions.AuthenticateChannel(connection, player.Username, session.Token);
                return session;
            }
            TestAssert.False(sessions.HasAddedChampions(player.Id), "nobody has them before a login");
            var first = Login("one", true);
            TestAssert.True(sessions.HasAddedChampions(player.Id), "a login on a PC that has them");
            sessions.Suspend("one");
            TestAssert.True(sessions.HasAddedChampions(player.Id), "a dropped connection does not take them away");
            sessions.ObserveAddedChampions("two", true);
            TestAssert.True(sessions.Resume("two", player.Username, first.Token) && sessions.HasAddedChampions(player.Id), "nor does the reconnection");
            Login("three", false);
            TestAssert.False(sessions.HasAddedChampions(player.Id), "a login on a PC without them");
        }
        finally { Directory.Delete(root, true); }
    }

    /// <summary>A host's price list names the release's champions only. Without a price for the added one, the store and the home page answered an error.</summary>
    [Check("server.added-champion-has-a-price-under-a-list-that-does-not-name-her")]
    public static void Priced()
    {
        const int added = AddedChampions.OldKarmaId;
        var champions = string.Join(",", AirGameDtos.AllChampionNames.Keys.Where(id => id != added)
            .Select(id => $$"""{"id":{{id}},"ip":{{(id == 43 ? 3150 : 450)}},"rp":{{(id == 43 ? 790 : 260)}}}"""));
        var prices = PlatformStorePrices.Parse($$"""
            {"champions":[{{champions}}],"skins":[{"id":43001,"rp":750},{"id":43002,"rp":520}],"runes":[],
             "bundles":[{"id":"bundle:rune-pages-7","rp":2600},{"id":"bundle:digital-collectors-pack","rp":1},{"id":"bundle:champions-bundle","rp":1}],
             "runePage":{"ip":6300,"rp":590},"sources":[],
             "boosts":[{"kind":"ip","unit":"days","amount":1,"rp":100},{"kind":"xp","unit":"days","amount":1,"rp":100},
                       {"kind":"ip","unit":"wins","amount":10,"rp":300},{"kind":"xp","unit":"wins","amount":10,"rp":300}]}
            """);
        TestAssert.Equal<int?>(3150, prices.ChampionIp(added), "her IP price is Karma's");
        TestAssert.Equal<int?>(790, prices.ChampionRp(added), "and her RP price");
        TestAssert.Equal<int?>(520, prices.SkinRp(added * 1000 + 2), "each skin costs what Karma's costs");
        TestAssert.True(prices.ChampionBasis(added) is not null && prices.ChampionBasis(43) is null, "the note says the price is ours");
        TestAssert.True(prices.ChampionIp(9999) is null && prices.SkinRp(9999001) is null, "nothing else gets a price");
        // Throws when a listed champion has no price. With her files in the AIR folder she is one of them.
        var catalog = new PlatformStoreCatalog(new PlatformEconomyRules(), TemporaryDirectory("added-champion-prices"), prices: prices);
        TestAssert.Equal(AirGameDtos.AllChampionNames.ContainsKey(added), catalog.TryGetStockChampion(added, out _), "the store lists her where her files are");
    }

    [Check("server.added-champion-needs-every-players-files")]
    public static void Offered() => OfferedAsync().GetAwaiter().GetResult();

    private static async Task OfferedAsync()
    {
        const int added = AddedChampions.OldKarmaId;
        if (!AirGameDtos.ChampionNames.ContainsKey(added))
        {
            Console.WriteLine("added-champion-needs-every-players-files: not run, the game and AIR folders have no added champion");
            return;
        }
        var root = TemporaryDirectory("added-champion-games");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"), root);
            await using var manager = NonLaunchingManager(root);
            var clock = new ManualClock();
            var sessions = new PlatformSessions(accounts);
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock) { Push = (_, _) => { }, HasAddedChampions = sessions.HasAddedChampions };
            var rpc = new PlatformServices(accounts, sessions, games);
            PlatformAccount Player(string name, bool has)
            {
                sessions.ObserveAddedChampions(name, has);
                return AirPaidContentChecks.SignIn(accounts, sessions, name, maxed: true);
            }
            var (host, friend, without) = (Player("addedhost", true), Player("addedfriend", true), Player("addedwithout", false));
            bool Listed(PlatformAccount account) => ((ArrayCollection)rpc.Route(account.Username, "inventoryService", "getAvailableChampions", [])!)
                .Cast<AsObject>().Any(c => Convert.ToInt32(c["championId"]) == added);
            TestAssert.True(Listed(host), "a client with the files is told of her");
            TestAssert.False(Listed(without), "a client without them is not");

            int Lobby(PlatformAccount owner, string name) => Convert.ToInt32(((AsObject)games.Create(accounts.Get(owner.Id), name, "", GameMaps.Normal, 10,
                AirGameDtos.BlindPickConfigId, GameMaps.ClassicMode, "NONE"))["id"]);
            void Start(PlatformAccount owner, int id) => games.Start(owner.Id, id, Convert.ToInt64(((AsObject)games.Current(owner.Id)!)["optimisticLock"]));
            bool Refused(Action action) => AirPaidContentChecks.Refused(action, PlatformGames.AddedChampionMissing);

            // Everyone has them: a bot of her and a pick of her are taken, and nobody without them may join the lobby.
            var all = Lobby(host, "Everyone");
            games.Join(accounts.Get(friend.Id), all, "");
            games.AddBot(host.Id, added, Team.Chaos, 0);
            TestAssert.Throws<AirFault>(() => games.Join(accounts.Get(without.Id), all, ""), "a player without the files cannot join a lobby that has her bot");
            games.RemoveBot(host.Id, added, Team.Chaos);
            Start(host, all);
            games.Pick(friend.Id, added);
            games.Quit(friend.Id);
            games.Quit(host.Id);

            // One player lacks them: nobody may pick her or add her, whoever asks.
            var mixed = Lobby(host, "Mixed");
            games.Join(accounts.Get(without.Id), mixed, "");
            TestAssert.True(Refused(() => games.AddBot(host.Id, added, Team.Chaos, 0)), "no bot of her");
            Start(host, mixed);
            TestAssert.True(Refused(() => games.Pick(host.Id, added)), "nobody picks her");
            games.Pick(host.Id, ChampionCatalog.All.First(c => c.Id != added).Id);
        }
        finally { Directory.Delete(root, true); }
    }

    private static void Write(string file, string text)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        File.WriteAllText(file, text);
    }

    private static void Pack(string zip, string version, string? extra = null)
    {
        static string Hash(string text) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text)));
        static object File_(string path, string text, string? replaces = null) => replaces is null
            ? new { path, size = text.Length, sha256 = Hash(text) } : new { path, size = text.Length, sha256 = Hash(text), replaces = new[] { Hash(replaces) } };
        var game = new List<object>
        {
            File_("DATA/Characters/OldKarma/OldKarma.inibin", "body"), File_(Sound, "new sound", "stock sound"),
            File_("DATA/Sounds/FMOD/LoL_Audio_de_DE.fev", "new sound", "stock sound"),
        };
        if (extra is not null) game.Insert(0, File_(extra, "x"));
        File.Delete(zip);
        using var archive = ZipFile.Open(zip, ZipArchiveMode.Create);
        void Add(string name, string text) { using var writer = new StreamWriter(archive.CreateEntry(name).Open()); writer.Write(text); }
        Add("pack.json", JsonSerializer.Serialize(new { version, game, air = new[] { File_(Catalog, "new catalog", "stock catalog") }, texts = new[] { "fr_FR", "de_DE" } }));
        Add("game/DATA/Characters/OldKarma/OldKarma.inibin", "body");
        Add("game/" + Sound, "new sound");
        Add("game/DATA/Sounds/FMOD/LoL_Audio_de_DE.fev", "new sound");
        if (extra is not null) Add("game/" + extra, "x");
        Add("air/" + Catalog, "new catalog");
        Add("texts/fr_FR.json", "{\"a\":\"2\",\"b\":\"é\"}");
        Add("texts/de_DE.json", "{\"b\":\"c\"}");
    }
}
