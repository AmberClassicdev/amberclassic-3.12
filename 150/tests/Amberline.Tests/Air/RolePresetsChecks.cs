using Amberline.Core;
using Amberline.Data;
using Amberline.Platform;
using Amberline.Server;
using RtmpSharp.IO;
using static Amberline.Tests.Air.AirQueueChecks;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL (owner's ask, 28 December 2026): a mastery page and a rune page per role in every account (PlatformRolePresets).</summary>
public static class RolePresetsChecks
{
    private const string Names = "Preset Top,Preset Jungle,Preset Mid,Preset ADC,Preset Support";

    [Check("server.air312-role-presets-are-legal-pages")]
    public static void LegalPages()
    {
        var tree = new MasteryCatalog(GameData.Default.Paths);
        var runes = new RuneCatalog(GameData.Default.Paths);
        TestAssert.Equal(Names, string.Join(",", PlatformRolePresets.Masteries.Select(p => p.Name)));
        TestAssert.Equal(Names, string.Join(",", PlatformRolePresets.Runes.Select(p => p.Name)));
        foreach (var preset in PlatformRolePresets.Masteries)
            TestAssert.Equal(30, MasteryPage.Create(tree, preset.Talents).TotalPoints, preset.Name);
        foreach (var preset in PlatformRolePresets.Runes)
        {
            var slots = preset.Slots();
            int[] Of(int first, int count) => Enumerable.Range(first, count).Select(slot => slots[slot]).ToArray();
            var page = RunePage.Create(runes, red: Of(1, 9), yellow: Of(10, 9), blue: Of(19, 9), black: Of(28, 3));
            TestAssert.Equal(30, page.AllIds.Count(), preset.Name);
        }
    }

    /// <summary>An account from before the presets, with pages of its own: they are added at the login, once, and nothing of the player's changes.</summary>
    [Check("server.air312-role-presets-keep-the-players-pages")]
    public static void KeepsThePlayersPages()
    {
        var root = TemporaryDirectory("league-air312-presets");
        try
        {
            var directory = Path.Combine(root, "accounts");
            long id, summoner;
            using (var accounts = new PlatformAccounts(directory))
            {
                (id, summoner) = accounts.RegisterPublic("presetsold", "testing-password", "Presets Old") is var made ? (made.Id, made.SummonerId) : default;
                var mine = accounts.GetRunePages(id);
                mine[1] = mine[1] with { Name = "Mine", Slots = new() { [1] = 5245 }, IsCurrent = true };
                mine[0] = mine[0] with { IsCurrent = false, Name = "Later" };
                accounts.SaveRunePages(id, summoner, mine);
                new PlatformMasteryBooks(directory).Save(summoner,
                    [new(1, "Mine", false, new() { [512] = 4 }, DateTime.UtcNow), new(4, "Preset mid", true, new() { [513] = 1 }, DateTime.UtcNow)]);

                var data = Login(root, accounts, directory, id);
                var sent = ((System.Collections.IList)((AsObject)((AsObject)data["allSummonerData"])["spellBook"])["bookPages"]).Cast<AsObject>().ToArray();
                TestAssert.Equal(Names, string.Join(",", sent.Select(p => (string)p["name"]).Where(n => n.StartsWith("Preset"))), "the login's own answer has them");
                var pages = accounts.GetRunePages(id);
                TestAssert.Equal(AirLine.MaximumRunePages, pages.Length, "no page is added");
                TestAssert.Equal("Later:0:False,Mine:1:True", string.Join(",", pages.Take(2).Select(p => $"{p.Name}:{p.Slots.Count}:{p.IsCurrent}")));
                TestAssert.True(pages.Skip(2).Take(5).All(p => p.Slots.Count == 30 && !p.IsCurrent));
                TestAssert.Equal("5245", string.Join(",", accounts.Get(id).Loadout.RedRunes!), "the match's runes are the current page's");
                var book = new PlatformMasteryBooks(directory).For(summoner, null);
                TestAssert.Equal("Mine,Preset mid,Preset Top,Preset Jungle,Preset ADC,Preset Support", string.Join(",", book.Select(p => p.Name)));
                TestAssert.True(book[1].Current && book[1].Talents.Count == 1 && book.Count(p => p.Current) == 1, "the player's own Preset mid stays, and stays current");

                // The player empties one page, renames another and deletes a mastery page.
                pages[2] = pages[2] with { Slots = [] };
                pages[3] = pages[3] with { Name = "Page 4", Slots = [] };
                accounts.SaveRunePages(id, summoner, pages);
                new PlatformMasteryBooks(directory).Save(summoner, book.Where(p => p.Name != "Preset Top").ToArray());
            }
            using (var accounts = new PlatformAccounts(directory))
            {
                Login(root, accounts, directory, id);
                var pages = accounts.GetRunePages(id);
                TestAssert.Equal("Preset Top:0,Page 4:0", string.Join(",", pages.Skip(2).Take(2).Select(p => $"{p.Name}:{p.Slots.Count}")), "not given twice");
                TestAssert.False(new PlatformMasteryBooks(directory).For(summoner, null).Any(p => p.Name == "Preset Top"), "a deleted page stays deleted");
            }
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>A new full account has them at its first login; one that starts at level 1 has them once it can use them, also after the host's change.</summary>
    [Check("server.air312-role-presets-wait-for-the-level")]
    public static void WaitForTheLevel()
    {
        var root = TemporaryDirectory("league-air312-presets-level");
        try
        {
            var directory = Path.Combine(root, "accounts");
            using var accounts = new PlatformAccounts(directory);
            string RuneNames(long id) => string.Join(",", accounts.GetRunePages(id).Where(p => p.Slots.Count == 30).Select(p => p.Name));
            string Masteries(long id) => string.Join(",", new PlatformMasteryBooks(directory).For(accounts.Get(id).SummonerId, null).Skip(1).Select(p => p.Name));

            var full = accounts.RegisterPublic("presetsfull", "testing-password", "Presets Full").Id;
            Login(root, accounts, directory, full);
            TestAssert.Equal((Names, Names), (RuneNames(full), Masteries(full)));
            TestAssert.True(accounts.GetRunePages(full)[0] is { IsCurrent: true, Slots.Count: 0 }, "the current page is the player's");

            var fresh = accounts.RegisterPublic("presetsfresh", "testing-password", "Presets Fresh", maxed: false).Id;
            Login(root, accounts, directory, fresh);
            TestAssert.Equal(("", ""), (RuneNames(fresh), Masteries(fresh)), "level 1 can use none");
            accounts.SetProgress(fresh, everything: true, 30);
            Login(root, accounts, directory, fresh);
            TestAssert.Equal((Names, Names), (RuneNames(fresh), Masteries(fresh)), "given once everything is open");

            // The host lowers the level: the pages are emptied, then given again when it is back.
            TestAssert.True(accounts.SetProgress(full, everything: false, 5));
            new PlatformMasteryBooks(directory).Reset(accounts.Get(full).SummonerId);
            new PlatformRolePresets(directory).Reset(full);
            Login(root, accounts, directory, full);
            TestAssert.Equal(("", ""), (RuneNames(full), Masteries(full)));
            accounts.SetProgress(full, everything: true, 30);
            Login(root, accounts, directory, full);
            TestAssert.Equal((Names, Names), (string.Join(",", Names.Split(',').Where(RuneNames(full).Split(',').Contains)), Masteries(full)));
        }
        finally { DeleteDirectory(root); }
    }

    /// <summary>A game server seats a player who chose a preset of each kind.</summary>
    [Check("server.air312-role-presets-reach-the-match")]
    public static void ReachTheMatch()
    {
        var root = TemporaryDirectory("league-air312-presets-match");
        try
        {
            var directory = Path.Combine(root, "accounts");
            using var accounts = new PlatformAccounts(directory);
            var account = accounts.RegisterPublic("presetsmatch", "testing-password", "Presets Match");
            var rpc = Session(root, accounts, directory, account.Id);
            rpc.Route("c", "clientFacadeService", "getLoginDataPacketForUser", []);
            for (var i = 0; i < PlatformRolePresets.Runes.Length; i++)
            {
                var runes = accounts.GetRunePages(account.Id).Single(p => p.Name == PlatformRolePresets.Runes[i].Name);
                accounts.SelectRunePage(account.Id, account.SummonerId, runes.PageId);
                var page = new PlatformMasteryBooks(directory).For(account.SummonerId, null).Single(p => p.Name == PlatformRolePresets.Masteries[i].Name);
                rpc.Route("c", "masteryBookService", "selectDefaultMasteryBookPage", [PlatformMasteryBooks.PageDto(account.SummonerId, page)]);
                var seated = MatchRoster.ValidateLoadout(accounts.Get(account.Id).Loadout);
                TestAssert.Equal(30, seated.Masteries.TotalPoints, page.Name);
                TestAssert.Equal(30, seated.Runes.AllIds.Count(), runes.Name);
            }
        }
        finally { DeleteDirectory(root); }
    }

    private static AsObject Login(string root, PlatformAccounts accounts, string directory, long id) =>
        (AsObject)Session(root, accounts, directory, id).Route("c", "clientFacadeService", "getLoginDataPacketForUser", [])!;

    private static PlatformServices Session(string root, PlatformAccounts accounts, string directory, long id)
    {
        var sessions = new PlatformSessions(accounts);
        var account = accounts.Get(id);
        var session = sessions.Login("c", account.Username, sessions.IssueTicket(account), AirLine.ClientVersion);
        TestAssert.True(sessions.AuthenticateChannel("c", account.Username, session.Token));
        return new PlatformServices(accounts, sessions, new PlatformGames(accounts, NonLaunchingManager(root), "127.0.0.1"),
            masteryBooks: new PlatformMasteryBooks(directory), rolePresets: new PlatformRolePresets(directory));
    }
}
