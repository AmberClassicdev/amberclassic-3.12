using System.Net;
using System.Text.RegularExpressions;
using Amberline.Network.Protocol;
using Amberline.Platform;
using Amberline.Server;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using RtmpSharp.IO;
using RtmpSharp.Net;

namespace Amberline.Tests.Air;

/// <summary>The operator's panel (PlatformAdminPage): what each form changes, who may reach it, and what the clients then get.</summary>
public static class AdminPanelChecks
{
    private const string Password = "panel-password";

    [Check("server.admin-panel-edits-an-account")]
    public static void EditsAnAccount() => WithPanel(async panel =>
    {
        var account = panel.Accounts.RegisterPublic("panelone", Password, "Panel One");
        var page = $"/manage/accounts/{account.Id}";
        async Task Refused(string action, string says, params (string, string)[] fields)
        {
            var (status, body, _) = await panel.PostAsync(page, $"{page}/{action}", fields);
            TestAssert.Equal(HttpStatusCode.BadRequest, status, action);
            TestAssert.True(body.Contains(says, StringComparison.Ordinal), $"{action} says why: {body}");
        }
        async Task Saved(string action, params (string, string)[] fields)
        {
            var (status, body, to) = await panel.PostAsync(page, $"{page}/{action}", fields);
            TestAssert.True(status == HttpStatusCode.Redirect && to!.StartsWith($"{page}?done=", StringComparison.Ordinal), $"{action}: {status} {body}");
            TestAssert.True((await panel.Http.GetStringAsync(to)).Contains("<p class=notice role=status>", StringComparison.Ordinal), $"{action} says it is done");
        }

        // Rank, icon and crests, and the DTOs the client reads them from.
        await Saved("profile", ("tier", "DIAMOND"), ("icon", "547"), ("crest", "GreatTeammate"), ("crest", "HonorableOpponent"));
        account = panel.Accounts.Get(account.Id);
        TestAssert.Equal(("DIAMOND", 547, 12), (account.SeasonTier, account.ProfileIconId, panel.Kudos.Badges(account)));
        TestAssert.Equal("DIAMOND", AirDtos.Summoner(account)["seasonTwoTier"]);
        TestAssert.Equal("DIAMOND", ((AsObject)AirDtos.PublicSummonerData(account)["summoner"])["seasonTwoTier"]);
        TestAssert.Equal(12, panel.Kudos.PendingBadges(account), "the next login congratulates");
        // The client's own saves keep a given icon, and take any the clients hold but no other.
        panel.Games.SaveProfileIcon(account.Id, 547, help: true);
        panel.Games.SaveProfileIcon(account.Id, 42);
        TestAssert.Throws<ArgumentOutOfRangeException>(() => panel.Games.SaveProfileIcon(account.Id, 501));
        await Refused("profile", "Choose a rank.", ("tier", "CHALLENGER"), ("icon", "1"));
        await Refused("profile", "Choose an icon", ("tier", "GOLD"), ("icon", "501"));
        TestAssert.Equal(("DIAMOND", 42), (panel.Accounts.Get(account.Id).SeasonTier, panel.Accounts.Get(account.Id).ProfileIconId), "a refused form changes nothing");
        await Saved("profile", ("tier", "UNRANKED"), ("icon", "42"));
        TestAssert.Equal(0, panel.Kudos.Badges(account));
        TestAssert.Equal("UNRANKED", AirDtos.Summoner(panel.Accounts.Get(account.Id))["seasonTwoTier"]);

        // The league: Challenger has no division, and None takes it away.
        await Refused("league", "Choose a division", ("league", "GOLD"), ("division", "VI"), ("points", "1"));
        await Refused("league", "from 0 to 100", ("league", "GOLD"), ("division", "II"), ("points", "101"));
        await Refused("league", "Choose one of these leagues", ("league", "MASTER"), ("division", "I"), ("points", "1"));
        await Saved("league", ("league", "CHALLENGER"), ("division", "IV"), ("points", "250"));
        TestAssert.Equal(new PlatformLeague("CHALLENGER", "I", 250), panel.Accounts.Get(account.Id).League);
        await Saved("league", ("league", ""), ("division", "I"), ("points", "0"));
        TestAssert.True(panel.Accounts.Get(account.Id).League is null && !panel.Accounts.HasLeagues, "no league left");

        await Saved("honor", ("friendly", "3"), ("helpful", "4"), ("teamwork", "5"), ("honorable", "6"));
        TestAssert.True(panel.Kudos.Totals(account.SummonerId).SequenceEqual([0, 3, 4, 5, 6]));

        await Saved("balance", ("ip", "6300"), ("rp", "975"));
        var economy = PlatformEconomy.For(panel.Accounts.Get(account.Id));
        TestAssert.Equal((6300L, 975L, true), (economy.Ip, economy.Rp, economy.AllUnlocked));
        TestAssert.Equal(1, panel.Notified.Count, "a connected client hears of its balance");
        await Refused("balance", "whole number", ("ip", "-1"), ("rp", "0"));

        // Level: from everything unlocked to 5, up to 12, and back.
        panel.Accounts.SaveLoadout(account.Id, panel.Accounts.Get(account.Id).Loadout with { Masteries = new() { [4112] = 1 } });
        panel.Books.Save(account.SummonerId, [new(1, "Mine", true, new() { [4112] = 1 }, DateTime.UnixEpoch)]);
        await Saved("level", ("mode", "level"), ("level", "5"));
        account = panel.Accounts.Get(account.Id);
        TestAssert.Equal((5, 5, false), (account.Loadout.SummonerLevel, account.Economy!.Level, account.Economy.AllUnlocked));
        TestAssert.True(account.Loadout.Masteries is null or { Count: 0 }, "the masteries are emptied");
        TestAssert.Equal(0, panel.Books.For(account.SummonerId, null).Single().Talents.Count, "and the book with them");
        TestAssert.Equal(2, PlatformAccounts.RunePagesFor(account).Length);
        TestAssert.True(PlatformEconomy.CanPlay(account, PlatformEconomy.ChampionId(account.Loadout.Champion), panel.Accounts.EconomyRules));
        TestAssert.Equal((6300L, 975L), (account.Economy.Ip, account.Economy.Rp), "the balances stay");
        panel.Accounts.SaveLoadout(account.Id, account.Loadout);
        await Saved("level", ("mode", "level"), ("level", "12"));
        panel.Accounts.SaveLoadout(account.Id, panel.Accounts.Get(account.Id).Loadout);
        await Refused("level", "from 1 to 30", ("mode", "level"), ("level", "31"));
        await Saved("level", ("mode", "everything"), ("level", "12"));
        account = panel.Accounts.Get(account.Id);
        TestAssert.Equal((30, true), (account.Loadout.SummonerLevel, account.Economy!.AllUnlocked));
        TestAssert.Equal(panel.Accounts.EconomyRules.MaximumRunePages, PlatformAccounts.RunePagesFor(account).Length);

        // Not while a lobby holds the account.
        panel.Games.Create(account, "Held", "", 1, 2, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE");
        await Refused("level", "in a queue, a lobby or a game", ("mode", "level"), ("level", "5"));
        await Refused("delete", "in a queue, a lobby or a game", ("confirm", "Panel One"));

        await Refused("password", "do not match", ("password", "another-password"), ("confirm", "something-else"));
        await Saved("password", ("password", "another-password"), ("confirm", "another-password"));
        TestAssert.True(panel.Accounts.Authenticate("panelone", Password) is null && panel.Accounts.Authenticate("panelone", "another-password") is not null);
        await Saved("disable");
        TestAssert.True(panel.Accounts.Authenticate("panelone", "another-password") is null && panel.Accounts.Get(account.Id).AccessRemovedAt is not null);
        await Saved("password", ("password", Password), ("confirm", Password));
        TestAssert.True(panel.Accounts.Get(account.Id).AccessRemovedAt is null, "a new password enables it");
    });

    [Check("server.admin-panel-deletes-an-account")]
    public static void DeletesAnAccount() => WithPanel(async panel =>
    {
        var kept = panel.Accounts.RegisterPublic("panelkept", Password, "Panel Kept");
        var gone = panel.Accounts.RegisterPublic("panelgone", Password, "Panel Gone");
        foreach (var account in new[] { kept, gone }) panel.Kudos.SetBadges(account.Summoner, 8);
        var page = $"/manage/accounts/{gone.Id}";
        TestAssert.Equal(HttpStatusCode.BadRequest, (await panel.PostAsync(page, page + "/delete", ("confirm", "Panel Kept"))).Status);
        TestAssert.True(panel.Accounts.Find(gone.Id) is not null, "the name must match");
        await panel.PostAsync("/manage/server", "/manage/server/cheats", ("who", "chosen"), ("account", $"{gone.Id}"), ("account", $"{kept.Id}"));
        TestAssert.Equal("/manage/accounts?done=delete", (await panel.PostAsync(page, page + "/delete", ("confirm", "panel gone"))).Location);
        TestAssert.True(panel.Accounts.Find(gone.Id) is null && panel.Accounts.Find(kept.Id) is not null);
        TestAssert.Equal((8, 0), (panel.Kudos.Badges(kept), panel.Kudos.Badges(gone)), "a new account of that name has no crest");
        TestAssert.True(Settings(panel).CheatAccounts!.SequenceEqual([kept.Id]));
        using var missing = await panel.Http.GetAsync(page);
        TestAssert.Equal(HttpStatusCode.NotFound, missing.StatusCode);
    });

    [Check("server.admin-panel-server-settings")]
    public static void ServerSettings() => WithPanel(async panel =>
    {
        var account = panel.Accounts.RegisterPublic("panelset", Password, "Panel Set");
        TestAssert.True(panel.Admin.MayCheat(account.Id), "every account until a list is saved");
        await panel.PostAsync("/manage/server", "/manage/server/cheats", ("who", "chosen"));
        TestAssert.True(!panel.Admin.MayCheat(account.Id) && Settings(panel).CheatAccounts is { Length: 0 });
        await panel.PostAsync("/manage/server", "/manage/server/cheats", ("who", "chosen"), ("account", $"{account.Id}"), ("account", "999"));
        TestAssert.True(panel.Admin.MayCheat(account.Id) && Settings(panel).CheatAccounts!.SequenceEqual([account.Id]));
        await panel.PostAsync("/manage/server", "/manage/server/cheats", ("who", "everyone"));
        TestAssert.True(panel.Admin.MayCheat(999) && Settings(panel).CheatAccounts is null);

        var on = AirGameDtos.ChampionNames.Keys.Where(id => id != 22).Select(id => ("champion", $"{id}")).ToArray();
        await panel.PostAsync("/manage/server", "/manage/server/champions", on);
        TestAssert.True(!panel.Accounts.Controls.IsEnabled(22) && panel.Accounts.Controls.IsEnabled(1) && Settings(panel).DisabledChampions!.SequenceEqual([22]));
        TestAssert.Equal(HttpStatusCode.BadRequest, (await panel.PostAsync("/manage/server", "/manage/server/champions")).Status, "never all of them off");

        await panel.PostAsync("/manage/server", "/manage/server/store");
        TestAssert.True(panel.Accounts.Controls.PaidContentOff && Settings(panel).PaidContentOff);
        TestAssert.False((await panel.Http.GetStringAsync($"/manage/accounts/{account.Id}")).Contains("name=rp", StringComparison.Ordinal), "no RP while it is off");
        await panel.PostAsync("/manage/server", "/manage/server/store", ("on", "on"));
        TestAssert.True(!panel.Accounts.Controls.PaidContentOff && Settings(panel) is { PaidContentOff: false, DataRoot: "data" }, "the other settings stay");
    });

    [Check("server.admin-panel-is-local-and-csrf-protected")]
    public static void LocalAndProtected() => WithPanel(async panel =>
    {
        var account = panel.Accounts.RegisterPublic("panelsafe", Password, "<b>Safe</b>");
        var page = $"/manage/accounts/{account.Id}";
        foreach (var path in new[] { "/manage", "/manage/live", "/manage/copy.js", "/manage/accounts", page, "/manage/server" })
        {
            using var local = await panel.Http.GetAsync(path);
            TestAssert.Equal(HttpStatusCode.OK, local.StatusCode, path);
            TestAssert.False((await local.Content.ReadAsStringAsync()).Contains("<b>Safe", StringComparison.Ordinal), $"{path}: a name is text");
            using var request = new HttpRequestMessage(HttpMethod.Get, path);
            request.Headers.Host = "public.example";
            using var rebound = await panel.Http.SendAsync(request);
            TestAssert.Equal(HttpStatusCode.NotFound, rebound.StatusCode, $"{path} from another host name");
        }
        string[] posts = [.. new[] { "profile", "honor", "balance", "level", "password", "logout", "disable", "delete" }.Select(action => $"{page}/{action}"),
            "/manage/server/store", "/manage/server/champions", "/manage/server/cheats", "/manage/games/stop"];
        foreach (var path in posts)
        {
            Dictionary<string, string> fields = new()
            {
                ["accountId"] = $"{account.Id}", ["tier"] = "GOLD", ["icon"] = "1", ["ip"] = "5", ["rp"] = "5", ["mode"] = "level", ["level"] = "3", ["who"] = "chosen",
                ["confirm"] = "<b>Safe</b>",
            };
            using var bare = await panel.Http.PostAsync(path, new FormUrlEncodedContent(fields));
            TestAssert.Equal(HttpStatusCode.BadRequest, bare.StatusCode, $"{path} without the form's token");
            using var request = new HttpRequestMessage(HttpMethod.Post, path) { Content = new FormUrlEncodedContent(fields) };
            request.Headers.Host = "public.example";
            using var rebound = await panel.Http.SendAsync(request);
            TestAssert.Equal(HttpStatusCode.NotFound, rebound.StatusCode, $"{path} from another host name");
        }
        var after = panel.Accounts.Get(account.Id);
        TestAssert.True(after is { SeasonTier: null, ProfileIconId: 0, Economy: null, AccessRemovedAt: null } && panel.Admin.MayCheat(account.Id) &&
            !panel.Accounts.Controls.PaidContentOff, "nothing changed");
        TestAssert.Equal(HttpStatusCode.BadRequest, (await panel.PostAsync("/manage", "/manage/games/stop", ("id", $"{Guid.NewGuid()}"))).Status, "no such game");
        TestAssert.False(AirRemoteTunnel.IsPublicPath("/manage/accounts") || AirRemoteTunnel.IsPublicPath("/manage/server"), "the friends' port has neither");
    });

    /// <summary>What the panel saved reaches the game server's roster and the loading screen's packet.</summary>
    [Check("server.admin-panel-reaches-the-loading-screen")]
    public static void ReachesTheLoadingScreen() => WithPanel(panel =>
    {
        var account = panel.Accounts.RegisterPublic("panelload", Password, "Panel Load");
        panel.Accounts.SetSeasonTier(account.Id, "PLATINUM");
        panel.Accounts.SetProfileIcon(account.Id, 508);
        panel.Kudos.SetBadges(account.Summoner, 4 | 8);
        var id = Convert.ToInt32(((AsObject)panel.Games.Create(panel.Accounts.Get(account.Id), "Load", "", 1, 10, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE"))["id"]);
        panel.Games.AddBot(account.Id, 1, Amberline.Core.Team.Chaos, 0);
        panel.Games.Start(account.Id, id, (long)(double)((AsObject)panel.Games.Get(account.Id, id))["optimisticLock"]);
        panel.Games.Pick(account.Id, 22);
        panel.Games.LockIn(account.Id);
        panel.Clock.Now = panel.Clock.Now.AddMinutes(2);
        panel.Games.Tick();
        var file = Path.Combine(Directory.GetDirectories(Path.Combine(panel.Root, "games")).Single(), "roster.json");
        var seats = MatchRoster.Read(file);
        TestAssert.Equal(("PLATINUM", 508, 12), (seats.Single(seat => !seat.IsBot).Rank, seats.Single(seat => !seat.IsBot).IconId, seats.Single(seat => !seat.IsBot).Badges));
        TestAssert.True(seats.Single(seat => seat.IsBot) is { Rank: null, IconId: 0, Badges: 0 });
        TestAssert.False(File.ReadAllText(Path.Combine(panel.Root, "accounts", "accounts.json")).Contains("\"IconId\"", StringComparison.OrdinalIgnoreCase), "no loadout keeps them");

        var participants = MatchRoster.ToParticipants(seats);
        var cards = participants.ToDictionary(seat => seat.PlayerId, seat => seat.Card);
        var units = new Patch150Units { LoadingCard = player => cards.GetValueOrDefault(player) };
        var packet = LoadingPackets.SynchVersionS2C(players: [.. participants.Select(seat => new LeagueLoadingPlayer(seat.PlayerId, seat.Name, seat.ChampionName,
            seat.Team == Amberline.Core.Team.Order ? 100 : 200, seat.SummonerSpell1, seat.SummonerSpell2, seat.SkinId))], mapId: 1, mode: "CLASSIC");
        var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.Span, units)!;
        TestAssert.Equal(Patch312Wire.SynchVersionLength, wire.Length);
        (string Rank, int Icon, byte Ally, byte Opponent) Entry(int index)
        {
            var entry = wire.AsSpan(0x0A + index * 181, 181);
            return (System.Text.Encoding.ASCII.GetString(entry.Slice(0x97, 16)).TrimEnd('\0'), BitConverter.ToInt32(entry[0xAF..]), entry[0xB3], entry[0xB4]);
        }
        TestAssert.Equal(("PLATINUM", 508, (byte)4, (byte)8), Entry(0));
        TestAssert.Equal(("UNRANKED", 0, (byte)0, (byte)0), Entry(1), "a bot");
        TestAssert.Equal(("", -1, (byte)0, (byte)0), Entry(2), "an empty seat");
        return Task.CompletedTask;
    });

    /// <summary>A match server that does not start frees the lobby's player at once and leaves its reason on the operator's page.</summary>
    [Check("server.admin-panel-names-a-game-that-did-not-start")]
    public static void NamesAGameThatDidNotStart() => WithPanel(async panel =>
    {
        TestAssert.False((await panel.Http.GetStringAsync("/manage")).Contains("Games that failed", StringComparison.Ordinal), "nothing failed yet");
        var account = panel.Accounts.RegisterPublic("panelfail", Password, "Panel Fail");
        int Create(string name) => Convert.ToInt32(((AsObject)panel.Games.Create(panel.Accounts.Get(account.Id), name, "", 1, 10, AirGameDtos.BlindPickConfigId, "CLASSIC", "NONE"))["id"]);
        var id = Create("Fails");
        panel.Games.Start(account.Id, id, (long)(double)((AsObject)panel.Games.Get(account.Id, id))["optimisticLock"]);
        panel.Games.Pick(account.Id, 22);
        panel.Games.LockIn(account.Id);
        panel.Clock.Now = panel.Clock.Now.AddMinutes(2);
        for (var wait = System.Diagnostics.Stopwatch.StartNew(); panel.Games.Failures().Length == 0 && wait.Elapsed < TimeSpan.FromSeconds(20);)
        {
            panel.Games.Tick();
            await Task.Delay(50);
        }
        panel.Games.Tick();
        var failure = panel.Games.Failures().Single();
        TestAssert.True(failure is { Played: false, Reason.Length: > 0 } && failure.Players.SequenceEqual(["Panel Fail"]), $"{failure}");
        TestAssert.Equal("FAILED_TO_START", ((AsObject)panel.Games.Get(account.Id, id))["gameState"], "the client goes back to its home");
        TestAssert.True(Create("Again") > id, "the player is free for another lobby");
        var page = await panel.Http.GetStringAsync("/manage");
        TestAssert.True(page.Contains("Games that failed (1)", StringComparison.Ordinal) && page.Contains("At launch", StringComparison.Ordinal) &&
            page.Contains(WebUtility.HtmlEncode(failure.Reason), StringComparison.Ordinal), "the operator's page names it and why");
    });

    private static PlatformSettings Settings(Panel panel) =>
        HostMode.ReadOrDefault(panel.SettingsFile);

    private sealed record Panel(string Root, PlatformAccounts Accounts, PlatformGames Games, PlatformKudos Kudos, PlatformMasteryBooks Books, PlatformAdminPage Admin,
        HttpClient Http, string SettingsFile, List<long> Notified, AirQueueChecks.ManualClock Clock)
    {
        /// <summary>Sends a form as the browser does: with the token of <paramref name="from"/>.</summary>
        public async Task<(HttpStatusCode Status, string Body, string? Location)> PostAsync(string from, string to, params (string Name, string Value)[] fields)
        {
            var page = await Http.GetStringAsync(from);
            var token = Regex.Match(page, "<input type=hidden name=\"([^\"]+)\" value=\"([^\"]+)\">");
            var id = Regex.Match(page, "name=accountId value=(\\d+)");
            var form = fields.Select(field => KeyValuePair.Create(field.Name, field.Value))
                .Append(new(token.Groups[1].Value, WebUtility.HtmlDecode(token.Groups[2].Value)));
            if (id.Success) form = form.Append(new("accountId", id.Groups[1].Value));
            using var answer = await Http.PostAsync(to, new FormUrlEncodedContent(form));
            return (answer.StatusCode, await answer.Content.ReadAsStringAsync(), answer.Headers.Location?.ToString());
        }
    }

    /// <summary>The home host has the panel too: only for the browser that came through <c>/open</c>, never under another name nor on the friends' port.</summary>
    [Check("server.admin-panel-home-needs-the-host-session", TimeoutSeconds = 120)]
    public static void TheHomeHostsPanelNeedsItsSession() => HomePanelAsync().GetAwaiter().GetResult();

    private static async Task HomePanelAsync()
    {
        var saved = new[] { "GAME_DATA_ROOT", "AIR_CLIENT_ROOT" }.ToDictionary(name => name, Environment.GetEnvironmentVariable);
        var home = HostModeChecks.Home.Create("league-admin-panel-home");
        long id;
        using (var store = new PlatformAccounts(home.Loop.Paths.Data)) id = store.RegisterPublic("panelhome", Password, "Panel Home").Id;
        HostInviteChecks.WriteSettings(home, new { serverName = "Test Server", hostAccount = id, airRoot = saved["AIR_CLIENT_ROOT"] ?? home.Air });
        var run = Task.Run(() => HostMode.RunAsync(home.Loop));
        try
        {
            using var browser = HostSessionChecks.Browser(home);
            using var stranger = home.Client();
            await HostModeChecks.WaitForHealthAsync(browser, "ready", run);
            await home.SignInAsync(browser);
            foreach (var path in new[] { "/manage/accounts", $"/manage/accounts/{id}", "/manage/server" })
            {
                using (var own = await browser.GetAsync(path)) TestAssert.Equal(HttpStatusCode.OK, own.StatusCode, path);
                using (var refused = await stranger.GetAsync(path)) TestAssert.False(refused.IsSuccessStatusCode, path + " without the session");
                using var renamed = new HttpRequestMessage(HttpMethod.Get, path);
                renamed.Headers.Host = "attacker.example";
                using (var answer = await browser.SendAsync(renamed)) TestAssert.Equal(HttpStatusCode.NotFound, answer.StatusCode, path + " under another name");
                using (var remote = await browser.SendAsync(HostSessionChecks.Request("GET", $"https://127.0.0.1:{home.RemotePort}{path}")))
                    TestAssert.Equal(HttpStatusCode.NotFound, remote.StatusCode, path + " on the friends' port");
            }
            using (var post = await stranger.PostAsync("/manage/server/economy", new FormUrlEncodedContent([])))
                TestAssert.False(post.IsSuccessStatusCode || post.Headers.Location?.ToString().Contains("done=", StringComparison.Ordinal) == true, "a form without the session");
            var server = await browser.GetStringAsync("/manage/server");
            TestAssert.False(server.Contains("action=\"/manage/server/cheats\"", StringComparison.Ordinal), "the home host's cheat switch stays in its Settings");
        }
        finally
        {
            await home.StopAsync(run);
            foreach (var pair in saved) Environment.SetEnvironmentVariable(pair.Key, pair.Value);
        }
        HostModeChecks.Delete(home.Root);
    }

    /// <summary>
    /// The home host's /manage (Advanced) names a game whose match server did not start, played through the client's own calls; only the host's
    /// signed-in browser on this PC reads the page.
    /// </summary>
    [Check("server.admin-panel-home-names-a-game-that-did-not-start", TimeoutSeconds = 180)]
    public static void TheHomeHostNamesAGameThatDidNotStart() => HomeFailureAsync().GetAwaiter().GetResult();

    private static async Task HomeFailureAsync()
    {
        const string heading = "Games that failed";
        var saved = new[] { "GAME_DATA_ROOT", "AIR_CLIENT_ROOT" }.ToDictionary(name => name, Environment.GetEnvironmentVariable);
        var home = HostModeChecks.Home.Create("league-admin-panel-home-failure");
        long id;
        using (var store = new PlatformAccounts(home.Loop.Paths.Data)) id = store.RegisterPublic("panelhome", Password, "Panel Home").Id;
        HostInviteChecks.WriteSettings(home, new { serverName = "Test Server", hostAccount = id, airRoot = saved["AIR_CLIENT_ROOT"] ?? home.Air });
        var run = Task.Run(() => HostMode.RunAsync(home.Loop));
        try
        {
            using var browser = HostSessionChecks.Browser(home);
            using var stranger = home.Client();
            await HostModeChecks.WaitForHealthAsync(browser, "ready", run);
            await home.SignInAsync(browser);
            TestAssert.False((await browser.GetStringAsync("/manage")).Contains(heading, StringComparison.Ordinal), "nothing failed yet");

            var ticket = System.Text.Json.JsonDocument.Parse(await HostInviteChecks.LoginAsync(browser, "panelhome", Password, HttpStatusCode.OK)).RootElement.GetProperty("token").GetString()!;
            var air = new RtmpClient(new Uri($"rtmp://127.0.0.1:{home.RtmpPort}"), new SerializationContext(), ObjectEncoding.Amf3);
            try
            {
                await air.ConnectAsync();
                var login = (AsObject)await air.InvokeAsync<object>("my-rtmps", "loginService", "login",
                    AirWire.Object("com.riotgames.platform.login.AuthenticationCredentials",
                        ("username", "panelhome"), ("authToken", ticket), ("clientVersion", AirLine.ClientVersion)));
                TestAssert.True(await air.LoginAsync("panelhome", (string)login["token"]), "the channel login succeeds");
                Task<object> Game(string operation, params object?[] args) => air.InvokeAsync<object>("my-rtmps", "gameService", operation, args!);
                var game = (AsObject)await Game("createPracticeGame", Air170WireChecks.PracticeConfig("Fails", "CLASSIC", AirDtos.Maps()[0], 4, 1, null, "NONE"));
                await Game("startChampionSelection", game["id"], game["optimisticLock"]);
                await Game("selectChampion", 22.0);
                await Game("championSelectCompleted");
                var page = "";
                for (var wait = System.Diagnostics.Stopwatch.StartNew(); !page.Contains(heading, StringComparison.Ordinal) && wait.Elapsed < TimeSpan.FromSeconds(60); await Task.Delay(500))
                    page = await browser.GetStringAsync("/manage");
                TestAssert.True(page.Contains(heading + " (1)", StringComparison.Ordinal) && page.Contains("Panel Home", StringComparison.Ordinal) &&
                    page.Contains("At launch", StringComparison.Ordinal), "Advanced names the game, its player and when it failed");
            }
            finally { air.Close(); }

            using (var refused = await stranger.GetAsync("/manage"))
                TestAssert.False(refused.IsSuccessStatusCode || (await refused.Content.ReadAsStringAsync()).Contains(heading, StringComparison.Ordinal), "without the session");
            using var renamed = new HttpRequestMessage(HttpMethod.Get, "/manage");
            renamed.Headers.Host = "attacker.example";
            using (var answer = await browser.SendAsync(renamed)) TestAssert.Equal(HttpStatusCode.NotFound, answer.StatusCode, "under another name");
            using (var remote = await browser.SendAsync(HostSessionChecks.Request("GET", $"https://127.0.0.1:{home.RemotePort}/manage")))
                TestAssert.Equal(HttpStatusCode.NotFound, remote.StatusCode, "on the friends' port");
        }
        finally
        {
            await home.StopAsync(run);
            foreach (var pair in saved) Environment.SetEnvironmentVariable(pair.Key, pair.Value);
        }
        HostModeChecks.Delete(home.Root);
    }

    /// <summary>"Sign up now": the client's file names the Platform's /signup, which leads to the server's own page, or says sign-ups are closed.</summary>
    [Check("server.air312-sign-up-link", TimeoutSeconds = 120)]
    public static void SignUpNowLeadsToTheServersOwnPage() => SignUpLinkAsync().GetAwaiter().GetResult();

    private static async Task SignUpLinkAsync()
    {
        var saved = new[] { "GAME_DATA_ROOT", "AIR_CLIENT_ROOT" }.ToDictionary(name => name, Environment.GetEnvironmentVariable);
        var home = HostModeChecks.Home.Create("league-sign-up-link");
        const string retail = "login_usernameLabel=Username\r\ncreateAccountURL=http://signup.leagueoflegends.com\r\nlegalURL=x\r\n";
        var texts = new[] { "en_US", "fr_FR" }.Select(locale => Path.Combine(home.Root, "copy", "mod", "lgn", "locale", "login", locale, "Login2.properties")).ToArray();
        foreach (var text in texts)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(text)!);
            File.WriteAllText(text, retail);
        }
        Amberline.AirCompanion.AirOverlay.Configure(Path.Combine(home.Root, "copy"), new Uri("http://127.0.0.1:8690/"), 8393);
        foreach (var text in texts)
            TestAssert.Equal(retail.Replace("http://signup.leagueoflegends.com", "http://127.0.0.1:8690/signup", StringComparison.Ordinal), File.ReadAllText(text));
        File.WriteAllText(texts[0], retail);
        TestAssert.Equal(2, Amberline.AirCompanion.AirOverlay.SetSignUpUrl(Path.Combine(home.Root, "copy")), "an install made before gets it at its start");
        TestAssert.Equal(File.ReadAllText(texts[1]), File.ReadAllText(texts[0]));

        long id;
        using (var store = new PlatformAccounts(home.Loop.Paths.Data)) id = store.RegisterPublic("signuphost", Password, "Sign Up Host").Id;
        HostInviteChecks.WriteSettings(home, new { serverName = "Test Server", publicHost = "play.example.org", addressSource = HostAddress.Typed, hostAccount = id,
            publicRegistrationUrl = "https://play.example.org/register" });
        var run = Task.Run(() => HostMode.RunAsync(home.Loop));
        try
        {
            using var browser = HostSessionChecks.Browser(home);
            await HostModeChecks.WaitForHealthAsync(browser, "ready", run);
            await home.SignInAsync(browser);
            var signUp = $"https://127.0.0.1:{home.RemotePort}/signup";
            using (var closed = await browser.SendAsync(HostSessionChecks.Request("GET", signUp)))
                TestAssert.True(closed.StatusCode == HttpStatusCode.OK && (await closed.Content.ReadAsStringAsync()).Contains("Sign-ups are closed", StringComparison.Ordinal));
            var page = await browser.GetStringAsync(HostSettingsPage.PagePath);
            var token = Regex.Match(page, "name=\"?(__[A-Za-z]+)\"? value=\"([^\"]+)\"");
            using (await browser.PostAsync("/host/settings/register", new FormUrlEncodedContent([new(token.Groups[1].Value, WebUtility.HtmlDecode(token.Groups[2].Value)), new("on", "on")]))) { }
            using (var open = await browser.SendAsync(HostSessionChecks.Request("GET", signUp)))
                TestAssert.Equal((HttpStatusCode.Redirect, "https://play.example.org/register"), (open.StatusCode, open.Headers.Location?.OriginalString));
            page = await browser.GetStringAsync(HostSettingsPage.PagePath);
            TestAssert.True(page.Contains("<pre id=register-link class=message>https://play.example.org/register</pre>", StringComparison.Ordinal) &&
                !page.Contains(HostSelfRegistration.Warning, StringComparison.Ordinal), "Settings shows the same address, without the certificate warning");
        }
        finally
        {
            await home.StopAsync(run);
            foreach (var pair in saved) Environment.SetEnvironmentVariable(pair.Key, pair.Value);
        }
        HostModeChecks.Delete(home.Root);

        // The web server in front of the friends' port: only its sign-up page and My account, only from this machine, only under that name.
        var address = new Uri("https://play.example.org/register");
        bool Proxied(int port, string host, string path, IPAddress peer, int friends)
        {
            var context = new DefaultHttpContext();
            context.Connection.LocalPort = port;
            context.Connection.RemoteIpAddress = peer;
            context.Request.Host = new HostString(host);
            context.Request.Path = path;
            return Amberline.Platform.Program.IsRegistrationProxyRequest(context, 8690, address, friends);
        }
        TestAssert.True(Proxied(8691, "play.example.org", "/register", IPAddress.Loopback, 8691));
        TestAssert.False(Proxied(8691, "play.example.org", "/register", IPAddress.Parse("203.0.113.9"), 8691), "a peer from outside");
        TestAssert.True(Proxied(8691, "play.example.org", "/account", IPAddress.Loopback, 8691), "My account counts the real addresses too");
        TestAssert.False(Proxied(8691, "play.example.org", "/account", IPAddress.Parse("203.0.113.9"), 8691), "My account, a peer from outside");
        foreach (var path in new[] { "/Register", "/ACCOUNT" })
            TestAssert.True(Proxied(8691, "play.example.org", path, IPAddress.Loopback, 8691), "the web server takes any letter case, and so does this");
        TestAssert.False(Proxied(8690, "play.example.org", "/account", IPAddress.Loopback, 8691), "My account on the local port");
        TestAssert.False(Proxied(8691, "play.example.org", "/air/rtmp", IPAddress.Loopback, 8691), "another path");
        TestAssert.False(Proxied(8691, "203.0.113.10", "/register", IPAddress.Loopback, 8691), "another name");
        TestAssert.False(Proxied(8691, "play.example.org", "/register", IPAddress.Loopback, 0), "without home mode");
    }

    /// <summary>The login theme: theme.properties is one of the client's own files, and an install without it gets it back.</summary>
    [Check("server.air312-login-theme")]
    public static void InstallsKeepTheLoginTheme()
    {
        TestAssert.True(Amberline.AirCompanion.PlayerDownload.Allowed("air/theme.properties"), "the player's setup takes it");
        if (Environment.GetEnvironmentVariable("AIR_CLIENT_ROOT") is { Length: > 0 } client && Directory.Exists(client))
            foreach (var entry in Directory.EnumerateFileSystemEntries(client).Select(path => Path.GetFileName(path)))
                TestAssert.True(Amberline.AirCompanion.FolderMove.AirEntries.Contains(entry, StringComparer.OrdinalIgnoreCase), $"{entry} of the AIR client is shared");
        var root = AirQueueChecks.TemporaryDirectory("league-login-theme");
        var file = Path.Combine(root, "theme.properties");
        TestAssert.False(Amberline.AirCompanion.AirOverlay.RestoreLoginTheme(root) || File.Exists(file), "a client without that theme is left alone");
        Directory.CreateDirectory(Path.Combine(root, "mod", "lgn", "themes", "loginJinx"));
        TestAssert.True(Amberline.AirCompanion.AirOverlay.RestoreLoginTheme(root));
        TestAssert.Equal("themeConfig=loginJinx,parchment", File.ReadAllText(file));
        File.WriteAllText(file, "themeConfig=parchment");
        TestAssert.False(Amberline.AirCompanion.AirOverlay.RestoreLoginTheme(root), "a file that is there stays");
        TestAssert.Equal("themeConfig=parchment", File.ReadAllText(file));
        Directory.Delete(root, true);
    }

    private static void WithPanel(Func<Panel, Task> check) => RunAsync(check).GetAwaiter().GetResult();

    private static async Task RunAsync(Func<Panel, Task> check)
    {
        var root = AirQueueChecks.TemporaryDirectory("league-admin-panel");
        try
        {
            var settings = Path.Combine(root, "platform.json");
            Amberline.Host.HostFiles.Write(settings, new PlatformSettings("data", "server"));
            using var accounts = new PlatformAccounts(Path.Combine(root, "accounts"));
            await using var manager = AirQueueChecks.NonLaunchingManager(root);
            var clock = new AirQueueChecks.ManualClock();
            var kudos = new PlatformKudos(Path.Combine(root, "accounts"));
            var books = new PlatformMasteryBooks(Path.Combine(root, "accounts"));
            var games = new PlatformGames(accounts, manager, "127.0.0.1", clock) { Push = (_, _) => { }, HonorBadges = kudos.Badges };
            var sessions = new PlatformSessions(accounts);
            var notified = new List<long>();
            var admin = new PlatformAdminPage(accounts, sessions, games, manager, kudos, books, settings, notify: (id, _) => notified.Add(id),
                presets: new PlatformRolePresets(Path.Combine(root, "accounts")));
            var port = AirManagementChecks.FreePort();
            var builder = WebApplication.CreateBuilder(new WebApplicationOptions { Args = [] });
            builder.WebHost.ConfigureKestrel(options => options.Listen(IPAddress.Loopback, port));
            builder.Services.AddAntiforgery();
            await using var app = builder.Build();
            PlatformManagement.Map(app, accounts, port, AirManagementChecks.FreePort(), online: () => [], sessions: sessions, admin: admin);
            await app.StartAsync();
            try
            {
                using var http = new HttpClient(new HttpClientHandler { AllowAutoRedirect = false, UseProxy = false, CookieContainer = new CookieContainer() })
                    { BaseAddress = new Uri($"http://127.0.0.1:{port}"), Timeout = TimeSpan.FromSeconds(20) };
                await check(new Panel(root, accounts, games, kudos, books, admin, http, settings, notified, clock));
            }
            finally { await app.StopAsync(); }
        }
        finally { AirQueueChecks.DeleteDirectory(root); }
    }
}
