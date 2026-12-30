using Amberline.Platform;
using static Amberline.Tests.Air.AirSocialChecks;

namespace Amberline.Tests.Air;

/// <summary>
/// NOT RETAIL (owner's ask, 20 December 2026): every player is on every other player's friend list without a request
/// (AirXmppHost.AutoFriends, PlatformSocialStore.LinkEveryone). 3.12 line: Program turns it on; the class leaves it off.
/// </summary>
public static class AirAutoFriendsChecks
{
    [Check("server.p150-chat-makes-every-player-a-friend")]
    public static void EveryPlayerIsAFriend() => EveryPlayerAsync().GetAwaiter().GetResult();

    private static async Task EveryPlayerAsync()
    {
        var directory = Path.Combine(Path.GetTempPath(), "league-air-autofriends-" + Guid.NewGuid().ToString("N"));
        using var accounts = new PlatformAccounts(Path.Combine(directory, "accounts"));
        var sessions = new PlatformSessions(accounts);
        var alice = accounts.RegisterPublic("autoalice", "testing-password", "Alice");
        var bob = accounts.RegisterPublic("autobob", "testing-password", "Bob");
        var gone = accounts.RegisterPublic("autogone", "testing-password", "Gone");
        accounts.RemoveAccess(gone.Id);
        Authenticate(accounts, sessions, alice, "alice");
        Authenticate(accounts, sessions, bob, "bob");
        var social = Path.Combine(directory, "social");
        await using (var stock = new AirXmppHost(accounts, sessions, social, 0)) TestAssert.False(stock.AutoFriends, "off unless Program asks for it");

        await using (var host = new AirXmppHost(accounts, sessions, social, 0) { AutoFriends = true })
        {
            await host.StartAsync();
            await using var a = await SocialClient.ConnectAsync(host.Port, alice, sessions, "alice");
            var first = await a.RosterAsync("first");
            TestAssert.True(first.Contains(Jid(bob), StringComparison.Ordinal) && first.Contains("subscription='both'", StringComparison.Ordinal),
                "an offline player is already a mutual friend at the first login");
            TestAssert.False(first.Contains(Jid(gone), StringComparison.Ordinal), "a login whose access was removed is left out");

            await using var b = await SocialClient.ConnectAsync(host.Port, bob, sessions, "bob");
            TestAssert.True((await b.RosterAsync("bob")).Contains(Jid(alice), StringComparison.Ordinal), "the other side has the friend too");
            await a.SendAsync("<presence><status>here</status></presence>");
            await b.SendAsync("<presence><status>there</status></presence>");
            TestAssert.True((await a.ReadUntilAsync("there")).Contains(Jid(bob) + "/xiff", StringComparison.Ordinal),
                "the friend's presence reaches the online player");

            // A player who signs up while another is online appears on that player's list at once (roster push).
            var carol = accounts.RegisterPublic("autocarol", "testing-password", "Carol");
            Authenticate(accounts, sessions, carol, "carol");
            await using var c = await SocialClient.ConnectAsync(host.Port, carol, sessions, "carol");
            var pushed = await a.ReadUntilAsync(Jid(carol));
            TestAssert.True(pushed.Contains("jabber:iq:roster", StringComparison.Ordinal), "the new player is pushed in a roster set");
            var carolRoster = await c.RosterAsync("carol");
            TestAssert.True(carolRoster.Contains(Jid(alice), StringComparison.Ordinal) && carolRoster.Contains(Jid(bob), StringComparison.Ordinal),
                "the new player has every player");

            // Removing a friend is kept: the pair is made only once.
            await a.SendAsync($"<presence to='{Jid(bob)}' type='unsubscribe'/>");
            await a.ReadUntilAsync("subscription='remove'");
        }

        await using (var host = new AirXmppHost(accounts, sessions, social, 0) { AutoFriends = true })
        {
            await host.StartAsync();
            await using var a = await SocialClient.ConnectAsync(host.Port, alice, sessions, "alice");
            var again = await a.RosterAsync("again");
            TestAssert.False(again.Contains(Jid(bob), StringComparison.Ordinal), "a removed friend does not come back at the next login");
            TestAssert.True(again.Contains("name='Carol'", StringComparison.Ordinal), "the other friends stay");
        }
    }

    /// <summary>
    /// 3.12 line: the client's own default group name goes out, whatever the stored row says ("General" made the client move everyone at each
    /// login and lose the presences received meanwhile), and a folder deleted in the client (group old/new, no item) moves its friends.
    /// </summary>
    [Check("server.air312-roster-default-group-and-folder-move")]
    public static void DefaultGroupAndFolderMove() => DefaultGroupAsync().GetAwaiter().GetResult();

    private static async Task DefaultGroupAsync()
    {
        var directory = Path.Combine(Path.GetTempPath(), "league-air-groups-" + Guid.NewGuid().ToString("N"));
        using var accounts = new PlatformAccounts(Path.Combine(directory, "accounts"));
        var sessions = new PlatformSessions(accounts);
        var alice = accounts.RegisterPublic("groupalice", "testing-password", "Alice");
        var bob = accounts.RegisterPublic("groupbob", "testing-password", "Bob");
        Authenticate(accounts, sessions, alice, "alice");
        await using var host = new AirXmppHost(accounts, sessions, Path.Combine(directory, "social"), 0) { AutoFriends = true };
        await host.StartAsync();
        await using var a = await SocialClient.ConnectAsync(host.Port, alice, sessions, "alice");
        var first = await a.RosterAsync("first");
        TestAssert.True(first.Contains("<group>**Default</group>", StringComparison.Ordinal) && !first.Contains("General", StringComparison.Ordinal),
            "a friend in no folder is in the client's default group");

        await a.SendAsync($"<iq type='set' id='folder'><query xmlns='jabber:iq:roster'><item jid='{Jid(bob)}' name='Bob'><group>Duo</group></item></query></iq>");
        await a.ReadUntilAsync("<group>Duo</group>");
        await a.SendAsync("<iq type='set' id='other'><query xmlns='jabber:iq:roster'><group old='Trio' new='**Default'/></query></iq>");
        await a.ReadUntilAsync("id='other'");
        TestAssert.True((await a.RosterAsync("kept")).Contains("<group>Duo</group>", StringComparison.Ordinal), "another folder's friends stay");
        await a.SendAsync("<iq type='set' id='gone'><query xmlns='jabber:iq:roster'><group old='Duo' new='**Default'/></query></iq>");
        var moved = await a.ReadUntilAsync("<group>**Default</group>");
        TestAssert.True(moved.Contains("type='set'", StringComparison.Ordinal), "the move is pushed");
        TestAssert.False((await a.RosterAsync("after")).Contains("Duo", StringComparison.Ordinal), "a deleted folder does not come back");
    }
}
