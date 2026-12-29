using System.Globalization;
using System.Net;
using Amberline.Host;
using Amberline.Network.Protocol;
using Microsoft.AspNetCore.Antiforgery;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: the operator's panel beside <see cref="PlatformManagement"/>'s page: the running games, each account's own page (rank, icon, Honor,
/// balances, level, sign-in) and the server's switches. It has that page's rules: this PC only (<see cref="PlatformManagement.IsLocal"/>), and
/// an antiforgery token on every change. The home host reaches it from Advanced, behind its own sign-in (<see cref="HostGate"/>); who may use
/// the cheat commands stays in its Settings (<see cref="HostSettingsPage.CheatRule"/>).
/// </summary>
public sealed class PlatformAdminPage(PlatformAccounts accounts, PlatformSessions sessions, PlatformGames games, GameManager manager, PlatformKudos kudos,
    PlatformMasteryBooks masteries, string settingsFile, AirRemoteAccess? remoteAccess = null, AirXmppHost? chat = null, Action<long, object>? notify = null, bool home = false,
    PlatformRolePresets? presets = null)
{
    public const string AccountsPath = "/manage/accounts", ServerPath = "/manage/server", StopPath = "/manage/games/stop";

    // The accounts that may use the cheat commands; null: all of them, what an operator's start has always allowed.
    private volatile HashSet<long>? _cheats = HostMode.ReadOrDefault(settingsFile).CheatAccounts?.ToHashSet();

    /// <summary>The panel's rule for <see cref="PlatformGames.MayCheat"/>, read as a game starts.</summary>
    public bool MayCheat(long account) => _cheats is not { } chosen || chosen.Contains(account);

    public static string Nav(string current) => "<nav aria-label=Pages>" + string.Concat(
        new[] { ("/manage", "Overview"), (AccountsPath, "Accounts"), (ServerPath, "Server") }.Select(page =>
            $"<a href={page.Item1}{(page.Item1 == current ? " aria-current=page" : "")}>{page.Item2}</a>")) + "</nav>";

    /// <summary>The running games of the live part, each with its Stop button.</summary>
    public string Games(string field)
    {
        var board = games.HostBoard();
        static string Side(DashboardSeat[] seats) => seats.Length == 0 ? "—" : string.Join("<br>", seats.Select(seat => $"{Encode(seat.Player)}: {Encode(seat.Champion)}"));
        var rows = board.Cards.Select(card => $"<tr><td>{Encode(card.Map)}</td><td>{Side(card.Blue)}</td><td>{Side(card.Red)}</td>" +
            $"<td>{card.Since.ToUniversalTime().ToString("HH:mm:ss 'UTC'", CultureInfo.InvariantCulture)}</td><td>" +
            (card.CanEnd ? $"<form method=post action={StopPath}>{field}<input type=hidden name=id value=\"{card.Id:D}\"><button>Stop</button></form>" : "") + "</td></tr>");
        return $"<h2>Running games ({board.Cards.Length})</h2>" + (board.Lobbies is { } lobbies ? $"<p>{Encode(lobbies)}</p>" : "") +
            (board.Cards.Length == 0 ? "<p>No game is running.</p>"
                : "<p class=tip>Stop ends the game for everyone in it, without a result. Their game window then tries to reconnect: they close it.</p><div class=wide><table><thead><tr><th>Map</th><th>Blue team</th><th>Purple team</th><th>Since</th><th></th></tr></thead>" +
                  $"<tbody>{string.Concat(rows)}</tbody></table></div>") + FailedGames();
    }

    /// <summary>The games that failed since the start and why, or nothing: in the live part, and on the home host's Advanced, which has no live part.</summary>
    public string FailedGames()
    {
        var failures = games.Failures();
        return failures.Length == 0 ? "" : $"<h2>Games that failed ({failures.Length})</h2><p class=tip>Since the server started. No result is counted. A game window that was already open tries to reconnect: the player closes it.</p>" +
        "<div class=wide><table><thead><tr><th>Time</th><th>Map</th><th>Players</th><th>When</th><th>Reason</th></tr></thead><tbody>" +
        string.Concat(failures.Select(failure => $"<tr><td>{failure.At.ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss 'UTC'", CultureInfo.InvariantCulture)}</td>" +
            $"<td>{Encode(failure.Map)}</td><td>{string.Join("<br>", failure.Players.Select(Encode))}</td>" +
            $"<td>{(failure.Played ? "During the game" : "At launch")}</td><td>{Encode(failure.Reason)}</td></tr>")) + "</tbody></table></div>";
    }

    internal void Map(WebApplication app, int localPort)
    {
        void Get(string path, Func<HttpContext, IAntiforgery, IResult> page) => app.MapGet(path, (HttpContext context, IAntiforgery antiforgery) =>
            PlatformManagement.IsLocal(context, localPort) ? page(context, antiforgery) : Results.NotFound());
        // A refused change comes back as its page with the reason; nothing typed is repeated (a password may be in it).
        void Post(string path, Func<HttpContext, IAntiforgery, string, IResult> page, Func<IFormCollection, Task<string>> change) =>
            app.MapPost(path, async (HttpContext context, IAntiforgery antiforgery) =>
            {
                if (!PlatformManagement.IsLocal(context, localPort)) return Results.NotFound();
                try
                {
                    await antiforgery.ValidateRequestAsync(context);
                    return Results.Redirect(await change(await context.Request.ReadFormAsync(context.RequestAborted)));
                }
                catch (Exception ex) when (ex is ArgumentException or AntiforgeryValidationException or RemoteFault or SettingsUnreadableException
                    or IOException or UnauthorizedAccessException)
                {
                    return page(context, antiforgery, ex switch
                    {
                        AntiforgeryValidationException => "The page expired. Try again.",
                        SettingsUnreadableException or IOException or UnauthorizedAccessException => "The change could not be saved. Try again in a minute.",
                        // "(Parameter 'x')" is the code's own; the sentence before it is for the reader.
                        ArgumentException argument => argument.ParamName is null ? argument.Message : argument.Message.Split(" (Parameter")[0],
                        _ => ex.Message,
                    });
                }
            });
        void OnAccount(string action, Func<PlatformAccount, IFormCollection, string> change) =>
            Post($"{AccountsPath}/{{id:long}}/{action}", (context, antiforgery, problem) => AccountPage(context, antiforgery, problem), form =>
            {
                var id = long.TryParse(form["accountId"], NumberStyles.None, CultureInfo.InvariantCulture, out var chosen) ? chosen : 0;
                var account = accounts.Find(id) ?? throw new ArgumentException("This account no longer exists.");
                return Task.FromResult(change(account, form));
            });
        static string Done(PlatformAccount account, string done) => $"{AccountsPath}/{account.Id}?done={done}";

        Get(AccountsPath, (context, _) => AccountList(context));
        Get(AccountsPath + "/{id:long}", (context, antiforgery) => AccountPage(context, antiforgery, null));
        Get(ServerPath, (context, antiforgery) => ServerPage(context, antiforgery, null));
        Post(StopPath, (context, _, problem) => Problem(context, problem), async form =>
        {
            if (!Guid.TryParse(form["id"], out var id) || !games.HostBoard().Cards.Any(card => card.Id == id && card.CanEnd))
                throw new ArgumentException("This game is already over.");
            await manager.StopAsync(new HostGuest("", "", "", Admin: true), id);
            return "/manage";
        });

        OnAccount("profile", (account, form) =>
        {
            var tier = form["tier"].ToString();
            var icon = Whole(form, "icon", "The icon is a number.");
            // Checked before the first save, so a refused form changes nothing.
            if (!LoadingCard312.Ranks.Contains(tier)) throw new ArgumentException("Choose a rank.");
            if (icon != account.ProfileIconId && !PlatformAccounts.IsShippedIcon((int)Math.Min(icon, int.MaxValue)))
                throw new ArgumentException(PlatformAccounts.IconRefusal);
            var crests = form["crest"].Select(name => PlatformKudos.BadgeBits.GetValueOrDefault(name ?? "")).Aggregate(0, (all, bit) => all | bit);
            accounts.SetSeasonTier(account.Id, tier);
            if (icon != account.ProfileIconId) accounts.SetProfileIcon(account.Id, (int)icon);
            kudos.SetBadges(account.Summoner, crests);
            games.AccountChanged(account.Id);
            return Done(account, "profile");
        });
        OnAccount("league", (account, form) =>
        {
            var name = form["league"].ToString();
            var points = (int)Math.Min(Whole(form, "points", "League points are a whole number."), int.MaxValue);
            accounts.SetLeague(account.Id, name.Length == 0 ? null
                : new(name, name == PlatformLeague.Challenger ? PlatformLeague.Divisions[0] : form["division"].ToString(), points));
            return Done(account, "league");
        });
        OnAccount("honor", (account, form) =>
        {
            int Count(string name) => (int)Math.Min(Whole(form, name, "Honor counts are whole numbers."), int.MaxValue);
            kudos.SetTotals(account.SummonerId, Count("friendly"), Count("helpful"), Count("teamwork"), Count("honorable"));
            return Done(account, "honor");
        });
        OnAccount("balance", (account, form) =>
        {
            var rpOff = accounts.Controls.PaidContentOff;
            accounts.SetBalances(account.Id, Whole(form, "ip", "IP is a whole number."), rpOff ? null : Whole(form, "rp", "RP is a whole number."));
            notify?.Invoke(account.Id, AirDtos.AccountBalanceNotification(accounts.Get(account.Id), rpOff));
            return Done(account, "balance");
        });
        OnAccount("level", (account, form) =>
        {
            var everything = form["mode"] == "everything";
            if (!everything && form["mode"] != "level") throw new ArgumentException("Choose a level or everything unlocked.");
            var level = everything ? 30 : (int)Math.Min(Whole(form, "level", "The level is a number from 1 to 30."), int.MaxValue);
            var free = games.WhileFree(account.Id, () =>
            {
                if (!accounts.SetProgress(account.Id, everything, level)) return;
                masteries.Reset(account.SummonerId);
                presets?.Reset(account.Id);
            });
            if (!free) throw new ArgumentException("This player is in a queue, a lobby or a game. Change the level once they have left it.");
            // The client holds the level, the rune pages and the masteries from its login, and would save the old ones back.
            sessions.EndAccount(account.Id);
            return Done(account, "level");
        });
        OnAccount("password", (account, form) =>
        {
            // Never logged or echoed: the refusals name no value.
            var password = form["password"].ToString();
            if (password != form["confirm"].ToString()) throw new ArgumentException("The two passwords do not match.");
            accounts.SetPassword(account.Id, password);
            return Done(account, LogOut(account.Id) ? "password" : "unsaved");
        });
        OnAccount("logout", (account, _) => Done(account, LogOut(account.Id) ? "logout" : "unsaved"));
        OnAccount("disable", (account, _) =>
        {
            accounts.RemoveAccess(account.Id);
            return Done(account, LogOut(account.Id) ? "disable" : "unsaved");
        });
        OnAccount("delete", (account, form) =>
        {
            if (!string.Equals(form["confirm"].ToString().Trim(), account.Summoner, StringComparison.OrdinalIgnoreCase))
                throw new ArgumentException("Type the summoner name to delete the account.");
            if (games.DeleteAccount(account.Id) == DeleteOutcome.InGame)
                throw new ArgumentException("This player is in a queue, a lobby or a game. Delete the account once they have left it.");
            var saved = LogOut(account.Id);
            // Each step on its own: one that cannot be saved just now does not keep the others.
            foreach (var step in new Action[]
            {
                () => chat?.Forget(account.Id), () => kudos.SetBadges(account.Summoner, 0),
                () => { if (_cheats is { } chosen && chosen.Contains(account.Id)) SaveCheats([.. chosen.Where(id => id != account.Id)]); },
            })
                try { step(); }
                catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or ArgumentException or SettingsUnreadableException)
                {
                    Console.Error.WriteLine($"Amberline deleted an account but could not save every change: {ex.Message}");
                    saved = false;
                }
            return $"{AccountsPath}?done={(saved ? "delete" : "delete-unsaved")}";
        });

        Post(ServerPath + "/store", ServerPage, form =>
        {
            var off = form["on"] != "on";
            HostMode.Change(settingsFile, saved => saved with { PaidContentOff = off });
            accounts.Controls.PaidContentOff = off;
            return Task.FromResult(ServerPath + "?done=store");
        });
        Post(ServerPath + "/champions", ServerPage, form =>
        {
            var ticked = form["champion"].Select(value => int.TryParse(value, out var id) ? id : 0).ToHashSet();
            int[] disabled = [.. AirGameDtos.ChampionNames.Keys.Where(id => !ticked.Contains(id)).Order()];
            if (disabled.Length == AirGameDtos.ChampionNames.Count) throw new ArgumentException("Leave at least one champion on.");
            HostMode.Change(settingsFile, saved => saved with { DisabledChampions = disabled });
            accounts.Controls.DisabledChampions = disabled.ToHashSet();
            return Task.FromResult(ServerPath + "?done=champions");
        });
        if (!home) Post(ServerPath + "/cheats", ServerPage, form =>
        {
            var everyone = form["who"] == "everyone";
            if (!everyone && form["who"] != "chosen") throw new ArgumentException("Choose who may use the cheat commands.");
            var known = accounts.ListAccounts().Select(account => account.Id).ToHashSet();
            SaveCheats(everyone ? null : [.. form["account"].Select(value => long.TryParse(value, out var id) ? id : 0).Where(known.Contains).Distinct().Order()]);
            return Task.FromResult(ServerPath + "?done=cheats");
        });
    }

    private void SaveCheats(long[]? chosen)
    {
        HostMode.Change(settingsFile, saved => saved with { CheatAccounts = chosen, AllowCheats = false });
        _cheats = chosen?.ToHashSet();
    }

    // The sessions end first, in memory, so a token file that cannot be written never leaves the player logged in (UserRemoval.LogOut).
    private bool LogOut(long id)
    {
        sessions.EndAccount(id);
        return UserRemoval.Revoke(remoteAccess, id);
    }

    private static long Whole(IFormCollection form, string name, string problem) =>
        long.TryParse(form[name], NumberStyles.None, CultureInfo.InvariantCulture, out var value) ? value : throw new ArgumentException(problem);

    private static string Encode(string? text) => WebUtility.HtmlEncode(text ?? "");

    private static string Says(string? done, string? problem) => problem is not null ? $"<p class=problem role=alert>{Encode(problem)}</p>"
        : done is not null ? $"<p class=notice role=status>{done}</p>" : "";

    private static IResult Problem(HttpContext context, string problem) => PlatformManagement.OperatorPage(context, "Not changed", Nav(""),
        $"<h1>Nothing changed</h1>{Says(null, problem)}<p><a href=/manage>Back</a></p>", StatusCodes.Status400BadRequest);

    private static string LevelOf(PlatformAccount account) => account.Economy is null || account.Economy.AllUnlocked ? "30, everything unlocked"
        : account.Economy.Level.ToString(CultureInfo.InvariantCulture);

    private static string RankName(string rank) => rank == LoadingCard312.Ranks[0] ? "None" : rank[..1] + rank[1..].ToLowerInvariant();

    private IResult AccountList(HttpContext context)
    {
        var online = sessions.Online().Select(session => session.AccountId).ToHashSet();
        var rpOff = accounts.Controls.PaidContentOff;
        var all = accounts.ListAccounts().OrderBy(account => account.Summoner, StringComparer.OrdinalIgnoreCase).ToArray();
        var rows = all.Select(account =>
        {
            var economy = PlatformEconomy.For(account);
            return $"<tr><td><a href={AccountsPath}/{account.Id}>{Encode(account.Summoner)}</a></td><td>{Encode(account.Username)}</td>" +
                $"<td>{(account.AccessRemovedAt is not null ? "Disabled" : online.Contains(account.Id) ? "Online" : "Offline")}</td><td>{LevelOf(account)}</td>" +
                $"<td>{economy.Ip:N0}</td>{(rpOff ? "" : $"<td>{economy.Rp:N0}</td>")}<td>{RankName(account.SeasonTier ?? LoadingCard312.Ranks[0])}</td></tr>";
        });
        var done = context.Request.Query["done"].ToString() switch
        {
            "delete" => "The account is deleted.",
            "delete-unsaved" => "The account is deleted, but not every trace of it could be saved. The server's console says which.",
            _ => null,
        };
        return PlatformManagement.OperatorPage(context, "Accounts", Nav(AccountsPath), $"<h1>Accounts ({all.Length})</h1>{Says(done, null)}" +
            "<p><a href=/register>Create an account</a></p>" + (all.Length == 0 ? "<p>There is no account yet.</p>"
                : "<p hidden><label>Search<input type=search data-filter=\"#accounts tr\" autocomplete=off></label></p>" +
                  "<div class=wide><table><thead><tr><th>Summoner</th><th>Username</th><th>Status</th><th>Level</th><th>IP</th>" + (rpOff ? "" : "<th>RP</th>") +
                  $"<th>Season reward</th></tr></thead><tbody id=accounts>{string.Concat(rows)}</tbody></table></div>"));
    }

    private IResult AccountPage(HttpContext context, IAntiforgery antiforgery, string? problem)
    {
        var id = long.TryParse(context.Request.RouteValues["id"]?.ToString(), out var route) ? route : 0;
        if (accounts.Find(id) is not { } account)
            return PlatformManagement.OperatorPage(context, "Accounts", Nav(AccountsPath),
                $"<h1>This account no longer exists</h1><p><a href={AccountsPath}>Back to Accounts</a></p>", StatusCodes.Status404NotFound);
        var field = PlatformManagement.AntiforgeryField(context, antiforgery) + $"<input type=hidden name=accountId value={account.Id}>";
        string Form(string action, string inside, string button) =>
            $"<form method=post action={AccountsPath}/{account.Id}/{action}>{field}{inside}<button>{button}</button></form>";
        static string Number(string label, string name, long value, long min, long max) =>
            $"<label>{label}<input type=number name={name} min={min} max={max} value={value} required></label>";
        var economy = PlatformEconomy.For(account);
        var disabled = account.AccessRemovedAt is not null;
        var tier = account.SeasonTier ?? LoadingCard312.Ranks[0];
        var worn = kudos.Badges(account);
        var totals = kudos.Totals(account.SummonerId);
        var everything = account.Economy is null || account.Economy.AllUnlocked;
        // What each rank changes was read in the 3.12 clients (LoadingCard312, AirDtos.SeasonTier).
        static string Draws(string rank) => rank switch
        {
            "UNRANKED" => "", "BRONZE" => " (no banner, no frame)", "SILVER" => " (loading screen frame only)", _ => " (profile banner and loading screen frame)",
        };
        var done = context.Request.Query["done"].ToString() switch
        {
            "profile" => "The profile is saved. The rank and the icon show after the player's next login, and in the next game that starts.",
            "league" => "The league is saved. It shows after the player's next login.",
            "honor" => "The honor counts are saved.",
            "balance" => "The balances are saved.",
            "level" => "The level is saved, and the player was logged out.",
            "password" => "The password is changed, and the player was logged out. Send it to them privately.",
            "logout" => "The player was logged out.",
            "disable" => "The account is disabled, and the player was logged out.",
            "unsaved" => "Done, and the player was logged out, but their remote sign-in could not be ended for good. Log them out again in a minute.",
            _ => null,
        };
        string Crest(string name, string label) =>
            $"<label class=choice><input type=checkbox name=crest value={name}{((worn & PlatformKudos.BadgeBits[name]) != 0 ? " checked" : "")}>{label}</label>";
        var body = $"""
            <p><a href={AccountsPath}>Back to Accounts</a></p>
            <h1>{Encode(account.Summoner)}</h1>
            <p>Username {Encode(account.Username)}. Level {LevelOf(account)}.{(disabled ? " Disabled." : "")}</p>
            {Says(done, problem)}
            <h2>Profile</h2>
            {Form("profile", "<label>Season reward rank<select name=tier>" + string.Concat(LoadingCard312.Ranks.Select(rank =>
                $"<option value={rank}{(rank == tier ? " selected" : "")}>{RankName(rank)}{Draws(rank)}</option>")) + "</select></label>" +
                "<p class=tip>The 3.12 client has no Challenger banner or frame. Challenger is a league, below.</p>" +
                $"<label>Summoner icon<input type=number name=icon min=0 max=574 value={account.ProfileIconId} required></label>" +
                "<p class=tip>0 to 42 or 502 to 574. Players can choose any of them themselves.</p>" +
                "<fieldset><legend>Honor badges</legend>" + Crest("GreatLeader", "Great Leader") + Crest("GreatMentor", "Great Mentor") +
                Crest("GreatTeammate", "Great Teammate") + Crest("HonorableOpponent", "Honorable Opponent") +
                "<p class=tip>Teammates see the first ticked of Leader, Mentor and Teammate, or else Honorable Opponent. Opponents see Honorable Opponent only.</p></fieldset>", "Save profile")}
            <h2>Ranked solo league</h2>
            <p class=tip>The medal and the league page of the profile, the ranking, and what friends read in the chat list. It is not earned here: ranked games do not change it.
            While at least one account has a league, no profile shows a rating.</p>
            {Form("league", "<div class=pair><label>League<select name=league><option value=\"\">None</option>" + string.Concat(PlatformLeague.Tiers.Reverse().Select(name =>
                $"<option value={name}{(name == account.League?.Tier ? " selected" : "")}>{RankName(name)}</option>")) + "</select></label>" +
                "<label>Division<select name=division>" + string.Concat(PlatformLeague.Divisions.Select(name =>
                    $"<option{(name == account.League?.Division ? " selected" : "")}>{name}</option>")) + "</select></label>" +
                Number("League points", "points", account.League?.Points ?? 0, 0, PlatformLeague.MaximumChallengerPoints) + "</div>" +
                "<p class=tip>Challenger has no division. The other leagues go up to 100 points.</p>", "Save league")}
            <h2>Honor received</h2><p class=tip>The counts on the player's profile.</p>
            {Form("honor", "<div class=pair>" + Number("Friendly", "friendly", totals[PlatformKudos.Friendly], 0, PlatformKudos.MaximumTotal) +
                Number("Helpful", "helpful", totals[PlatformKudos.Helpful], 0, PlatformKudos.MaximumTotal) +
                Number("Teamwork", "teamwork", totals[PlatformKudos.Teamwork], 0, PlatformKudos.MaximumTotal) +
                Number("Honorable Opponent", "honorable", totals[PlatformKudos.Honorable], 0, PlatformKudos.MaximumTotal) + "</div>", "Save honor")}
            <h2>Balance</h2>
            {Form("balance", "<div class=pair>" + Number("IP", "ip", economy.Ip, 0, PlatformEconomy.MaxBalance) +
                (accounts.Controls.PaidContentOff ? "" : Number("RP", "rp", economy.Rp, 0, PlatformEconomy.MaxBalance)) + "</div>", "Save balance")}
            <h2>Level</h2>
            <p class=tip>Saving logs the player out. A lower level, or the end of "everything unlocked", empties their rune and mastery pages. What they bought stays.</p>
            {Form("level", $"<label class=choice><input type=radio name=mode value=everything{(everything ? " checked" : "")}>Level 30, everything unlocked</label>" +
                $"<label class=choice><input type=radio name=mode value=level{(everything ? "" : " checked")}>This level, with only what they own</label>" +
                Number("Level", "level", economy.Level, 1, 30), "Save level")}
            <h2>Sign-in</h2>
            <p>{(disabled ? "This account is disabled. A new password enables it again." : "A new password logs the player out.")}</p>
            {Form("password", "<label>New password<input type=password name=password required minlength=10 maxlength=128 autocomplete=new-password></label>" +
                "<label>Repeat the new password<input type=password name=confirm required minlength=10 maxlength=128 autocomplete=new-password></label>", "Set new password")}
            {(disabled ? "" : "<p></p>" + Form("logout", "", "Log out") + "<p class=tip>Disable keeps the account and its games, but nobody can log in with it.</p>" + Form("disable", "", "Disable account"))}
            <h2>Delete</h2><p class=tip>This cannot be undone. Past games keep the name.</p>
            {Form("delete", "<label>Type the summoner name to confirm<input name=confirm required autocomplete=off></label>", "Delete account")}
            """;
        return PlatformManagement.OperatorPage(context, account.Summoner, Nav(AccountsPath), body,
            problem is null ? StatusCodes.Status200OK : StatusCodes.Status400BadRequest);
    }

    private IResult ServerPage(HttpContext context, IAntiforgery antiforgery, string? problem)
    {
        var field = PlatformManagement.AntiforgeryField(context, antiforgery);
        var controls = accounts.Controls;
        var chosen = _cheats;
        var done = context.Request.Query["done"].ToString() switch
        {
            "store" => "Skins and RP: saved. Players see it after their next login.",
            "champions" => "The champion list is saved. Players see it after their next login.",
            "cheats" => "Cheat commands: saved for the games that start from now on.",
            _ => null,
        };
        var champions = AirGameDtos.ChampionNames.OrderBy(champion => champion.Value, StringComparer.OrdinalIgnoreCase).ToArray();
        var cheats = $"""
            <form method=post action={ServerPath}/cheats>{field}
            <label class=choice><input type=radio name=who value=everyone{(chosen is null ? " checked" : "")}>Every account</label>
            <label class=choice><input type=radio name=who value=chosen{(chosen is null ? "" : " checked")}>Only these accounts</label>
            <fieldset><legend>Accounts</legend><div class=pair>{string.Concat(accounts.ListAccounts().OrderBy(account => account.Summoner, StringComparer.OrdinalIgnoreCase).Select(account =>
                $"<label class=choice><input type=checkbox name=account value={account.Id}{(chosen?.Contains(account.Id) == true ? " checked" : "")}>{Encode(account.Summoner)}</label>"))}</div></fieldset>
            <button>Save</button></form>
            """;
        var body = $"""
            <h1>Server</h1>
            <p>These settings are kept when the server restarts.</p>
            {Says(done, problem)}
            <h2>Skins and RP</h2>
            <form method=post action={ServerPath}/store>{field}<label class=choice><input type=checkbox name=on value=on{(controls.PaidContentOff ? "" : " checked")}>Offer skins and RP</label>
            <p class=tip>When off, everyone plays the default looks and the store shows neither. Nothing owned is removed.</p><button>Save</button></form>
            <h2>Cheat commands</h2>
            {(home ? $"<p>Choose who may use them in <a href={HostSettingsPage.PagePath}>Settings</a>.</p>" : cheats)}
            <h2>Champions ({champions.Count(champion => controls.IsEnabled(champion.Key))} of {champions.Length} on)</h2>
            <p class=tip>Tick the champions players may pick.</p>
            <form method=post action={ServerPath}/champions>{field}
            <p hidden><label>Search<input type=search data-filter="#champions label" autocomplete=off></label></p>
            <div id=champions class=pair>{string.Concat(champions.Select(champion =>
                $"<label class=choice><input type=checkbox name=champion value={champion.Key}{(controls.IsEnabled(champion.Key) ? " checked" : "")}>{Encode(champion.Value)}</label>"))}</div>
            <button>Save</button></form>
            """;
        return PlatformManagement.OperatorPage(context, "Server", Nav(ServerPath), body, problem is null ? StatusCodes.Status200OK : StatusCodes.Status400BadRequest);
    }
}
