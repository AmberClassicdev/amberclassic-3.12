using System.Text.Json;
using Amberline.Platform;
using RtmpSharp.IO;
using RtmpSharp.IO.AMF3;
using static Amberline.Tests.Air.AirQueueChecks;

namespace Amberline.Tests.Air;

/// <summary>
/// 3.12 line: what AIR 3.12.13_10_08_16_20 asks that AIR 1.70 did not. Read from the client's code (air/AIR-312.md); none of it has run in the
/// real client yet.
/// </summary>
public static class Air312Checks
{
    private const string TradeAlias = AirProtocolNames.ChampionTradeMessage;

    /// <summary>
    /// The login queue's answer: AIR 3.12 (LoginQueueService) keeps the <c>lqt</c> object and sends it back as text in the login's authToken. The
    /// platform reads its own token out of it, and still takes the bare token.
    /// </summary>
    [Check("server.air312-login-token-comes-back-inside-lqt")]
    public static void TheLoginTokenComesBackInsideLqt()
    {
        TestAssert.Equal("abc", PlatformSessions.TicketOf("{\"token\":\"abc\"}"), "the client's JSON of lqt");
        TestAssert.Equal("abc", PlatformSessions.TicketOf("abc"), "a bare token");
        foreach (var odd in new[] { "{", "{}", "[1]", "{\"token\":5}", "" })
            TestAssert.Equal(odd, PlatformSessions.TicketOf(odd), "any other text is left as it is, and refused as an unknown ticket");
        var root = TemporaryDirectory("league-air312-lqt");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            var account = accounts.RegisterPublic("air312lqt", "testing-password", "Air Lqt");
            var sessions = new PlatformSessions(accounts);
            var rpc = new PlatformServices(accounts, sessions, new PlatformGames(accounts, NonLaunchingManager(root), "127.0.0.1"));
            AsObject Credentials(string token) => new("com.riotgames.platform.login.AuthenticationCredentials")
            {
                ["username"] = account.Username, ["authToken"] = token, ["clientVersion"] = AirLine.ClientVersion, ["password"] = "", ["locale"] = "en_US",
            };
            var session = (AsObject)rpc.Route("c", "loginService", "login",
                [Credentials(JsonSerializer.Serialize(new { token = sessions.IssueTicket(account) }))])!;
            TestAssert.True(sessions.AuthenticateChannel("c", account.Username, (string)session["token"]), "logged in");
            var refused = false;
            try { rpc.Route("d", "loginService", "login", [Credentials("{\"token\":\"not-a-ticket\"}")]); }
            catch (Exception) { refused = true; }
            TestAssert.True(refused, "an unknown token inside lqt is refused");
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>
    /// Trades (ChampionTradeLCDSController): the request, the answer and the cancel go through gameService.sendChampionTradeMessage, and the server
    /// hands each to the teammate it names. The sender's name is the session's, whatever the message says.
    /// </summary>
    [Check("server.air312-champion-trade-messages")]
    public static void ChampionTradeMessages() => TradesAsync().GetAwaiter().GetResult();

    private static async Task TradesAsync()
    {
        var root = TemporaryDirectory("league-air312-trades");
        try
        {
            await using var rig = new AirPartyQueueChecks.Rig(root);
            var asker = rig.SignIn("trade312asker");
            var other = rig.SignIn("trade312other");
            var enemy = rig.SignIn("trade312enemy");
            var lobby = (AsObject)rig.Games.Create(rig.Accounts.Get(asker.Id), "Trades", "", 1, 4, AirGameDtos.AllRandomConfigId, "CLASSIC", "NONE");
            var id = Convert.ToInt32(lobby["id"]);
            // The seats alternate: the enemy joins second, the teammate third.
            rig.Games.Join(rig.Accounts.Get(enemy.Id), id, "");
            rig.Games.Join(rig.Accounts.Get(other.Id), id, "");
            bool SameTeam(PlatformAccount a, PlatformAccount b) => new[] { "teamOne", "teamTwo" }.Any(team =>
                ((ArrayCollection)((AsObject)rig.Games.Get(asker.Id, id))[team]).Cast<AsObject>().Select(p => p["summonerInternalName"])
                    .Intersect([AirGameDtos.InternalName(a), AirGameDtos.InternalName(b)]).Count() == 2);
            TestAssert.True(SameTeam(asker, other) && !SameTeam(asker, enemy), "the seats");

            object? Send(PlatformAccount from, PlatformAccount to, string type, string? champion = null, string? sender = null) =>
                rig.Rpc.Route(from.Username, "gameService", "sendChampionTradeMessage", [new AsObject(TradeAlias)
                {
                    ["championTradeMessageType"] = type, ["senderInternalSummonerName"] = sender ?? AirGameDtos.InternalName(from),
                    ["receiverInternalSummonerName"] = AirGameDtos.InternalName(to), ["champion"] = champion,
                }]);
            bool Refused(Action call) { try { call(); return false; } catch (Exception exception) when (exception is AirFault or ArgumentException) { return true; } }
            TestAssert.True(Refused(() => Send(asker, other, "CHAMPION_TRADE_REQUEST", "Annie")), "no trade before the selection");

            rig.Games.Start(asker.Id, id, Convert.ToInt64(((AsObject)rig.Games.Get(asker.Id, id))["optimisticLock"]));
            var game = (AsObject)rig.Games.Get(asker.Id, id);
            TestAssert.Equal("POST_CHAMP_SELECT", game["gameState"]);
            int Champion(PlatformAccount who) => ((ArrayCollection)((AsObject)rig.Games.Get(who.Id, id))["playerChampionSelections"]).Cast<AsObject>()
                .Where(row => (string)row["summonerInternalName"] == AirGameDtos.InternalName(who)).Select(row => Convert.ToInt32(row["championId"])).Single();
            var (mine, theirs) = (Champion(asker), Champion(other));
            rig.Pushed.Clear();
            TestAssert.True(Send(asker, other, "CHAMPION_TRADE_REQUEST", AirGameDtos.AllChampionNames[mine], sender: AirGameDtos.InternalName(enemy)) is null);
            var (account, body) = rig.Pushed.Single();
            TestAssert.Equal(other.Id, account, "only the teammate named gets it");
            Air170WireChecks.RequireClientShapes(body, "ChampionTradeMessage");
            TestAssert.Equal(TradeAlias, body.TypeName);
            TestAssert.Equal("CHAMPION_TRADE_REQUEST", body["championTradeMessageType"]);
            TestAssert.Equal(AirGameDtos.InternalName(asker), body["senderInternalSummonerName"], "the sender is the session's own summoner");
            TestAssert.Equal(AirGameDtos.InternalName(other), body["receiverInternalSummonerName"]);
            TestAssert.Equal(AirGameDtos.AllChampionNames[mine], body["champion"]);

            TestAssert.True(Refused(() => Send(asker, enemy, "CHAMPION_TRADE_REQUEST", "Annie")), "not to the other team");
            TestAssert.True(Refused(() => Send(asker, asker, "CHAMPION_TRADE_REQUEST", "Annie")), "not to oneself");
            TestAssert.True(Refused(() => Send(asker, other, "CHAMPION_TRADE_ANYTHING")), "only the client's six kinds");
            TestAssert.True(Refused(() => Send(asker, other, "CHAMPION_TRADE_REQUEST", "NotAChampion")), "only a champion's name");
            TestAssert.Equal(1, rig.Pushed.Count, "a refused message goes nowhere");

            foreach (var type in new[] { "CHAMPION_TRADE_BUSY", "CHAMPION_TRADE_NOT_ALLOWED", "CHAMPION_TRADE_REJECT", "CHAMPION_TRADE_ACCEPT", "CHAMPION_TRADE_CANCELLED" })
            {
                rig.Pushed.Clear();
                Send(other, asker, type);
                TestAssert.Equal((asker.Id, type), (rig.Pushed.Single().Account, (string)rig.Pushed.Single().Body["championTradeMessageType"]));
            }
            // After the ACCEPT the asker's client calls tradeChampion, which swaps.
            rig.Rpc.Route(asker.Username, "gameService", "tradeChampion", [AirGameDtos.InternalName(other), (double)theirs]);
            TestAssert.Equal((theirs, mine), (Champion(asker), Champion(other)), "the two champions are swapped");
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>
    /// Rerolls (NOT RETAIL in a custom game): an All Random custom game gives each player two. The participants carry them, each roll draws a
    /// champion nobody holds and the player has not given back, and a refusal uses none.
    /// </summary>
    [Check("server.air312-all-random-custom-game-has-two-rerolls")]
    public static void AllRandomHasTwoRerolls() => RerollsAsync().GetAwaiter().GetResult();

    private static async Task RerollsAsync()
    {
        var root = TemporaryDirectory("league-air312-rerolls");
        try
        {
            await using var rig = new AirPartyQueueChecks.Rig(root);
            var (one, two) = (rig.SignIn("reroll312one"), rig.SignIn("reroll312two"));
            object? Call(PlatformAccount who, string operation) => rig.Rpc.Route(who.Username, "lcdsRerollService", operation, []);
            string Refused(Action call) { try { call(); return ""; } catch (AirFault fault) { return fault.ErrorCode; } }
            const string Critical = "championSelection_rerollCriticalError";
            AsObject Create(PlatformAccount owner, int config)
            {
                var made = (AsObject)rig.Games.Create(rig.Accounts.Get(owner.Id), "Rerolls " + config, "", 1, 4, config, "CLASSIC", "NONE");
                rig.Games.AddBot(owner.Id, 1, Amberline.Core.Team.Chaos, 0);
                return (AsObject)rig.Games.Get(owner.Id, Convert.ToInt32(made["id"]));
            }
            AsObject Game(PlatformAccount who, int game) => (AsObject)rig.Games.Get(who.Id, game);
            AsObject Seat(PlatformAccount who, int game) => new[] { "teamOne", "teamTwo" }.SelectMany(team => ((ArrayCollection)Game(who, game)[team]).Cast<AsObject>())
                .Single(row => row.ContainsKey("summonerId") && Convert.ToInt64(row["summonerId"]) == who.SummonerId);
            int[] Champions(PlatformAccount who, int game) => ((ArrayCollection)Game(who, game)["playerChampionSelections"]).Cast<AsObject>()
                .Select(row => Convert.ToInt32(row["championId"])).ToArray();

            var id = Convert.ToInt32(Create(one, AirGameDtos.AllRandomConfigId)["id"]);
            rig.Games.Join(rig.Accounts.Get(two.Id), id, "");
            TestAssert.Equal("com.riotgames.platform.game.PlayerParticipant", Seat(one, id).TypeName, "no reroll in the lobby");
            TestAssert.Equal(Critical, Refused(() => Call(one, "roll")), "nor a roll before the selection");
            rig.Games.Start(one.Id, id, Convert.ToInt64(Game(one, id)["optimisticLock"]));
            Air170WireChecks.RequireClientShapes(Game(one, id), "GameDTO");
            var seat = Seat(one, id);
            TestAssert.Equal("com.riotgames.platform.reroll.pojo.AramPlayerParticipant", seat.TypeName, "the type that shows the client's button");
            TestAssert.Equal(2, ((AsObject)seat["pointSummary"])["numberOfRolls"]);
            TestAssert.Equal(2, ((AsObject)Call(one, "getPointsBalance")!)["numberOfRolls"]);
            // The client reads its rerolls from the row that says it is its own: each player's push names that player alone.
            string[] Named(PlatformAccount who) => new[] { "teamOne", "teamTwo" }
                .SelectMany(team => ((ArrayCollection)rig.Pushed.Last(push => push.Account == who.Id && push.Body.ContainsKey(team)).Body[team]).Cast<AsObject>())
                .Where(row => row.TryGetValue("isMe", out var mine) && mine is true).Select(row => (string)row["summonerInternalName"]).ToArray();
            TestAssert.Equal(new[] { AirGameDtos.InternalName(one) }, Named(one));
            TestAssert.Equal(new[] { AirGameDtos.InternalName(two) }, Named(two));

            var seen = new List<int> { Mine() };
            int Mine() => ((ArrayCollection)Game(one, id)["playerChampionSelections"]).Cast<AsObject>()
                .Where(row => (string)row["summonerInternalName"] == AirGameDtos.InternalName(one)).Select(row => Convert.ToInt32(row["championId"])).Single();
            for (var left = 1; left >= 0; left--)
            {
                var others = Champions(one, id).Where(champion => champion != seen[^1]).Order().ToArray();
                rig.Pushed.Clear();
                var roll = (AsObject)Call(one, "roll")!;
                Air170WireChecks.RequireClientShapes(roll, "RollResult");
                TestAssert.Equal(Mine(), Convert.ToInt32(roll["championId"]), "the answer names the new champion");
                TestAssert.False(seen.Contains(Mine()) || others.Contains(Mine()), "one nobody holds, and not one given back");
                TestAssert.Equal(others, Champions(one, id).Where(champion => champion != Mine()).Order().ToArray(), "nobody else's changes");
                TestAssert.Equal(left, ((AsObject)roll["pointSummary"])["numberOfRolls"]);
                TestAssert.True(rig.Pushed.Any(push => push.Account == two.Id), "the other player is told");
                seen.Add(Mine());
            }
            TestAssert.Equal(Critical, Refused(() => Call(one, "roll")), "a third is refused");
            TestAssert.Equal(seen[^1], Mine(), "and changes nothing");
            TestAssert.Equal(2, ((AsObject)Call(two, "getPointsBalance")!)["numberOfRolls"], "each player has their own");
            rig.Clock.Now = rig.Clock.Now.AddSeconds(PlatformGames.AllRandomPostPickServerSeconds);
            TestAssert.Equal(Critical, Refused(() => Call(two, "roll")), "none once the time is up");
            var last = AirGameDtos.ChampionNames[seen[^1]];
            rig.Games.Tick();
            var roster = Amberline.Server.MatchRoster.Read(Directory.EnumerateFiles(Path.Combine(root, "games"), "roster.json", SearchOption.AllDirectories).Single());
            TestAssert.Equal(last, roster.Single(seated => seated.PlayerId == (int)one.SummonerId).Champion, "the game starts with the last one drawn");

            var blindOwner = rig.SignIn("reroll312blind");
            var blind = Create(blindOwner, AirGameDtos.BlindPickConfigId);
            id = Convert.ToInt32(blind["id"]);
            rig.Games.Start(blindOwner.Id, id, Convert.ToInt64(blind["optimisticLock"]));
            TestAssert.Equal("com.riotgames.platform.game.PlayerParticipant", Seat(blindOwner, id).TypeName, "blind pick keeps its Lock In button");
            TestAssert.Equal(Critical, Refused(() => Call(blindOwner, "roll")), "and has no reroll");
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>
    /// The calls AIR 3.12 makes by itself for what this server does not have: its league places (after every game), and the rerolls (its own
    /// profile), whose only quiet refusal is ServiceNotAvailableException.
    /// </summary>
    [Check("server.air312-leagues-and-rerolls-are-absent-quietly")]
    public static void LeaguesAndRerollsAreAbsentQuietly() => AbsentAsync().GetAwaiter().GetResult();

    private static async Task AbsentAsync()
    {
        var root = TemporaryDirectory("league-air312-absent");
        try
        {
            await using var rig = new AirPartyQueueChecks.Rig(root);
            var player = rig.SignIn("absent312");
            var leagues = (AsObject)rig.Rpc.Route(player.Username, "leaguesServiceProxy", "getMyLeaguePositions", [])!;
            Air170WireChecks.RequireClientShapes(leagues, "SummonerLeagueItemsDTO");
            TestAssert.Equal(0, ((ArrayCollection)leagues["summonerLeagues"]).Count, "no league place");
            AirFault? fault = null;
            try { rig.Rpc.Route(player.Username, "lcdsRerollService", "getPointsBalance", []); }
            catch (AirFault refused) { fault = refused; }
            TestAssert.Equal(AirProtocolNames.RerollNotAvailableException, fault?.Alias, "the one class RerollServiceImpl handles");
            TestAssert.True(Air170WireAuditChecks.Classes.Value.ContainsKey(fault!.Alias), "and the client registers it");
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>
    /// The league places the operator gives: the client's leagues go on with the first one, and each answer has the shape and the values AIR 3.12 reads
    /// (LeagueDataProvider.createDataProviders, ChallengerTierProvider, LeagueCache).
    /// </summary>
    [Check("server.air312-league-places")]
    public static void LeaguePlaces() => LeaguesAsync().GetAwaiter().GetResult();

    private static async Task LeaguesAsync()
    {
        var root = TemporaryDirectory("league-air312-places");
        try
        {
            await using var rig = new AirPartyQueueChecks.Rig(root);
            var top = rig.SignIn("league312a");
            var gold = rig.SignIn("league312b");
            var none = rig.SignIn("league312c");
            object? Ask(PlatformAccount who, string operation, params object[] args) => rig.Rpc.Route(who.Username, "leaguesServiceProxy", operation, args);
            static AsObject[] Rows(object? dto, string list) => ((ArrayCollection)((AsObject)dto!)[list]).Cast<AsObject>().ToArray();
            bool On() => Air170WireChecks.SystemStates(AirDtos.LoginData(none, leagues: rig.Accounts.HasLeagues)).GetProperty("leagueServiceEnabled").GetBoolean();
            TestAssert.True(!On(), "off while nobody has a place");
            TestAssert.True(Ask(top, "getChallengerLeague", "RANKED_SOLO_5x5") is null, "nobody in Challenger");

            rig.Accounts.SetLeague(top.Id, new("CHALLENGER", "I", 250));
            rig.Accounts.SetLeague(gold.Id, new("GOLD", "II", 40));
            TestAssert.True(On(), "on once somebody has a place");
            var mine = Rows(Ask(top, "getMyLeaguePositions"), "summonerLeagues").Single();
            Air170WireChecks.RequireClientShapes(mine, "SummonerLeagueItemDTO");
            TestAssert.Equal(("CHALLENGER", "I", 250, "RANKED_SOLO_5x5"), ((string)mine["tier"], (string)mine["rank"], (int)mine["leaguePoints"], (string)mine["queueType"]));
            var own = Rows(Ask(top, "getAllMyLeagues"), "summonerLeagues").Single();
            Air170WireChecks.RequireClientShapes(own, "LeagueListDTO");
            TestAssert.Equal(("CHALLENGER", top.Summoner), ((string)own["tier"], (string)own["requestorsName"]));
            // Another player opens the profile.
            var seen = Rows(Ask(none, "getAllLeaguesForPlayer", (double)gold.SummonerId), "summonerLeagues").Single();
            TestAssert.Equal(("GOLD", "II", gold.Summoner), ((string)seen["tier"], (string)seen["requestorsRank"], (string)seen["requestorsName"]));
            var entry = Rows(seen, "entries").Single();
            Air170WireChecks.RequireClientShapes(entry, "LeagueItemDTO");
            TestAssert.Equal((gold.Summoner, 40), ((string)entry["playerOrTeamName"], (int)entry["leaguePoints"]));
            TestAssert.Equal(0, Rows(Ask(none, "getAllMyLeagues"), "summonerLeagues").Length, "no place, no league");
            var ladder = Rows(Ask(none, "getChallengerLeague", "RANKED_SOLO_5x5"), "entries");
            TestAssert.Equal(top.Summoner, (string)ladder.Single()["playerOrTeamName"], "everybody sees Challenger");
            TestAssert.True(Ask(none, "getChallengerLeague", "RANKED_TEAM_5x5") is null, "no team has a place");
            TestAssert.Equal(0, Rows(Ask(none, "getLeaguesForTeam", "TEAM-1"), "summonerLeagues").Length);
            // The rows' icons, by summoner id; an unknown summoner is left out.
            rig.Accounts.SetProfileIcon(top.Id, 547);
            TestAssert.Equal($$"""{"{{top.SummonerId}}":547}""",
                (string)rig.Rpc.Route(none.Username, "summonerService", "getSummonerIcons", [new object[] { (double)top.SummonerId, (double)top.SummonerId, 999999d }])!);
            TestAssert.Equal("{}", (string)rig.Rpc.Route(none.Username, "summonerService", "getSummonerIcons", [Array.Empty<object>()])!);
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>The fields AIR 3.12 reads without a test, or whose absence opens a question: the accept window's length, the reward warnings.</summary>
    [Check("server.air312-new-game-fields")]
    public static void NewGameFields() => FieldsAsync().GetAwaiter().GetResult();

    private static async Task FieldsAsync()
    {
        var root = TemporaryDirectory("league-air312-fields");
        try
        {
            await using var rig = new AirPartyQueueChecks.Rig(root);
            var owner = rig.SignIn("fields312");
            var game = (AsObject)rig.Games.Create(rig.Accounts.Get(owner.Id), "Fields", "", 1, 2, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE");
            Air170WireChecks.RequireClientShapes(game, "GameDTO");
            TestAssert.Equal((int)AirLine.PopAcceptTime.TotalSeconds, game["joinTimerDuration"]);
            TestAssert.Equal(0, ((ArrayCollection)game["practiceGameRewardsDisabledReasons"]).Count, "an empty list, not null: null asks a question for uneven teams");
            foreach (var row in ((System.Collections.IEnumerable)rig.Games.List()).Cast<AsObject>()) Air170WireChecks.RequireClientShapes(row, "PracticeGameSearchResult");
            TestAssert.True(AirDtos.GameTypes().Cast<AsObject>().All(type => type["duplicatePick"] is false), "no mode takes a champion twice");
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>A custom game's name changes nothing: "[bots]" seats no bot and "[hard]" no harder one; a bot added by hand plays the
    /// client's spells for the game's mode, at the level chosen for it.</summary>
    [Check("server.air312-game-names-and-bot-seats")]
    public static void GameNamesAndBotSeats() => BotSeatsAsync().GetAwaiter().GetResult();

    private static async Task BotSeatsAsync()
    {
        var root = TemporaryDirectory("league-air312-bots");
        try
        {
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = NonLaunchingManager(root);
            var clock = new ManualClock();
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock) { Push = (_, _) => { } };
            var folder = Path.Combine(root, "games");
            foreach (var (map, size) in new[] { (1, 10), (8, 10), (10, 6) })
            {
                var owner = accounts.RegisterPublic("names" + map, "testing-password", "Names " + map);
                var mode = Amberline.Core.GameMaps.ModeOf(map);
                var id = Convert.ToInt32(((AsObject)games.Create(owner, $"Map {map} [bots] [hard]", "", map, size, AirGameDtos.BlindPickConfigId, mode, "NONE"))["id"]);
                foreach (var (champion, level, team) in new[] { (1, 0, Amberline.Core.Team.Chaos), (63, 1, Amberline.Core.Team.Chaos), (22, 2, Amberline.Core.Team.Order) })
                    games.AddBot(owner.Id, champion, team, level);
                games.Start(owner.Id, id, (long)(double)((AsObject)games.Get(owner.Id, id))["optimisticLock"]);
                var game = (AsObject)games.Get(owner.Id, id);
                TestAssert.Equal((2, 2), (((ArrayCollection)game["teamOne"]).Count, ((ArrayCollection)game["teamTwo"]).Count), $"map {map}: the name seats no bot");
                games.Pick(owner.Id, 86);
                games.LockIn(owner.Id);
                var before = Directory.Exists(folder) ? Directory.GetDirectories(folder) : [];
                clock.Now = clock.Now.AddMinutes(2);
                games.Tick();
                var bots = Amberline.Server.MatchRoster.Read(Path.Combine(Directory.GetDirectories(folder).Except(before).Single(), "roster.json")).Where(seat => seat.IsBot).ToDictionary(seat => seat.Champion);
                var bot = bots["Annie"];
                TestAssert.Equal("easy normal hard", $"{bot.BotProfile} {bots["Brand"].BotProfile} {bots["Ashe"].BotProfile}", $"map {map}: Beginner, Intermediate, Advanced");
                TestAssert.Equal(map == 8 ? "SummonerDot,SummonerHaste" : "SummonerDot,SummonerExhaust", $"{bot.SummonerSpell1},{bot.SummonerSpell2}",
                    $"map {map}: AnnieBotSummonerSpells{mode}.inibin");
            }
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>A new account's rune pages are empty and keep the client's own names: no ready-made page.</summary>
    [Check("server.air312-no-ready-made-rune-pages")]
    public static void NoReadyMadeRunePages()
    {
        var root = TemporaryDirectory("league-air312-runes");
        try
        {
            using var accounts = new PlatformAccounts(root);
            var account = accounts.Get(accounts.RegisterPublic("runes312", "testing-password", "Runes 312").Id);
            var pages = PlatformAccounts.RunePagesFor(account);
            TestAssert.True(pages.Count() > 1 && pages.All(page => page.Slots.Count == 0), "every page is empty");
            TestAssert.False(File.Exists(Path.Combine(root, "rune-presets.json")));
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>NOT RETAIL (owner's ask, 28 December 2026): every account owns the icons both clients hold, and keeps the one it had, also after a restart.</summary>
    [Check("server.air312-every-summoner-icon-is-unlocked")]
    public static void EverySummonerIconIsUnlocked()
    {
        var root = TemporaryDirectory("league-air312-icons");
        try
        {
            var directory = Path.Combine(root, "accounts");
            long id;
            using (var accounts = new PlatformAccounts(directory))
            {
                var account = accounts.RegisterPublic("icons312", "testing-password", "Icons 312", maxed: false);
                id = account.Id;
                accounts.SaveSummonerPreferences(id, account.SummonerId, 7);
                var sessions = new PlatformSessions(accounts);
                var session = sessions.Login("c", account.Username, sessions.IssueTicket(account), AirLine.ClientVersion);
                TestAssert.True(sessions.AuthenticateChannel("c", account.Username, session.Token));
                var rpc = new PlatformServices(accounts, sessions, new PlatformGames(accounts, NonLaunchingManager(root), "127.0.0.1"));
                var inventory = (AsObject)rpc.Route("c", "summonerIconService", "getSummonerIconInventory", [(double)account.SummonerId])!;
                TestAssert.Equal(string.Join(",", Enumerable.Range(502, 73)),
                    string.Join(",", ((System.Collections.IList)inventory["summonerIcons"]).Cast<AsObject>().Select(icon => icon["iconId"])));
                TestAssert.Equal(7, accounts.Get(id).ProfileIconId, "asking for the list changes nothing");
                rpc.Route("c", "summonerService", "updateProfileIconId", [574]);
            }
            using (var accounts = new PlatformAccounts(directory)) TestAssert.Equal(574, accounts.Get(id).ProfileIconId);
        }
        finally { DeleteDirectory(root); }
    }
}
