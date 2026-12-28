using System.Net;
using Amberline.Platform;

namespace Amberline.Tests.Air;

/// <summary>The limits on sign-in attempts and on connections per address.</summary>
public static class SignInLimitChecks
{
    [Check("server.sign-in-attempts-count-before-the-check")]
    public static void AttemptsSentTogetherStayWithinTheLimit()
    {
        var root = Path.Combine(Path.GetTempPath(), "amberline-sign-in-" + Guid.NewGuid().ToString("N"));
        try
        {
            var access = new AirRemoteAccess(root);
            var guesser = IPAddress.Parse("203.0.113.5");
            var begun = 0;
            // None of these has its answer yet: before, all of them were let through.
            Parallel.For(0, 200, _ => { if (access.TryBegin(guesser)) Interlocked.Increment(ref begun); });
            TestAssert.Equal(10, begun, "ten attempts at once, however many are sent");
            TestAssert.True(access.Throttled(guesser), "then the address waits");
            TestAssert.False(access.Throttled(IPAddress.Parse("203.0.113.6")), "another address does not");

            var player = IPAddress.Parse("198.51.100.7");
            for (var i = 0; i < 50; i++)
            {
                TestAssert.True(access.TryBegin(player), "good sign-ins never use the limit up");
                access.Succeeded(player);
            }
            access.TryBegin(player);
            access.TryBegin(player);
            access.Succeeded(player);
            for (var i = 0; i < 9; i++) TestAssert.True(access.TryBegin(player), "one failure counts once");
            TestAssert.False(access.TryBegin(player), "and stays counted after a good sign-in");
        }
        finally { if (Directory.Exists(root)) Directory.Delete(root, recursive: true); }
    }

    [Check("server.sign-in-limit-per-login")]
    public static void ManyAddressesShareOneLoginsLimit()
    {
        var clock = new SteppedClock();
        var access = new AirRemoteAccess(Path.Combine(Path.GetTempPath(), "amberline-sign-in-" + Guid.NewGuid().ToString("N")), clock);
        var home = IPAddress.Parse("198.51.100.7");
        TestAssert.True(access.TryBegin(home, "Player1"));
        access.Succeeded(home, "player1");
        var begun = 0;
        for (var i = 1; i <= 200; i++) if (access.TryBegin(IPAddress.Parse($"203.0.113.{i}"), i % 2 == 0 ? "player1" : " PLAYER1 ")) begun++;
        TestAssert.Equal(50, begun, "two hundred addresses, one login, fifty guesses");
        var fresh = IPAddress.Parse("192.0.2.1");
        TestAssert.True(access.RetryAfter(fresh, "player1") > TimeSpan.Zero, "a new address waits for that login");
        TestAssert.False(access.Throttled(fresh), "and only for that login");
        TestAssert.True(access.TryBegin(fresh, "player2"), "another login is free");
        for (var i = 0; i < 20; i++)
        {
            TestAssert.True(access.TryBegin(home, "player1"), "the player still signs in from the address they use");
            access.Succeeded(home, "player1");
        }
        for (var i = 0; i < 10; i++) TestAssert.True(access.TryBegin(home, "player1"));
        TestAssert.False(access.TryBegin(home, "player1"), "a known address keeps its own limit");
        clock.Now += TimeSpan.FromMinutes(15);
        TestAssert.True(access.TryBegin(fresh, "player1"), "the wait ends");
    }

    private sealed class SteppedClock : TimeProvider
    {
        public DateTimeOffset Now = new(2026, 1, 1, 0, 0, 0, TimeSpan.Zero);
        public override DateTimeOffset GetUtcNow() => Now;
    }

    [Check("server.sign-in-limit-counts-an-ipv6-network")]
    public static void AnIpv6NetworkIsOneAddress()
    {
        var access = new AirRemoteAccess(Path.Combine(Path.GetTempPath(), "amberline-sign-in-" + Guid.NewGuid().ToString("N")));
        for (var i = 1; i <= 10; i++) TestAssert.True(access.TryBegin(IPAddress.Parse($"2001:db8:1:2::{i:x}")));
        TestAssert.True(access.Throttled(IPAddress.Parse("2001:db8:1:2:ffff::1")), "the same /64");
        TestAssert.False(access.Throttled(IPAddress.Parse("2001:db8:1:3::1")), "another /64");
        TestAssert.False(access.Throttled(IPAddress.IPv6Loopback));
        for (var i = 0; i < 10; i++) access.TryBegin(IPAddress.Parse("203.0.113.9"));
        TestAssert.True(access.Throttled(IPAddress.Parse("::ffff:203.0.113.9")), "an IPv4 address in its IPv6 form is the same address");
    }

    [Check("server.password-is-not-the-name")]
    public static void ANewPasswordIsNotTheName()
    {
        string? Refused(string password) => PlatformAccounts.Refusals("jinx_player", password, "Get Jinxed").Password;
        TestAssert.True(Refused("Jinx_Player") is not null, "the username, in any case");
        TestAssert.True(Refused("get jinxed ") is not null, "the summoner name");
        TestAssert.True(Refused("short") is { } rule && rule != PlatformAccounts.NameAsPassword, "the length rule still speaks first");
        TestAssert.True(Refused("jinx_player and more") is null, "a longer password that holds the name is allowed");
        TestAssert.Equal(PlatformAccounts.NameAsPassword, HostPages.LoginProblem(PlatformAccounts.NameAsPassword).Text);
    }

    [Check("server.connections-per-address")]
    public static void OneAddressCannotHoldEveryConnection()
    {
        var limit = new ConnectionsPerAddress(2);
        var one = IPAddress.Parse("203.0.113.5");
        TestAssert.True(limit.TryOpen(one) && limit.TryOpen(one), "two connections");
        TestAssert.False(limit.TryOpen(one), "not a third");
        TestAssert.True(limit.TryOpen(IPAddress.Parse("203.0.113.6")), "another address is free to connect");
        limit.Close(one);
        TestAssert.True(limit.TryOpen(one), "a closed connection makes room");
    }
}
