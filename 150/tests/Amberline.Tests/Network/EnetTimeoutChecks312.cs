using System.Diagnostics;
using Amberline.Network.Transport;

namespace Amberline.Tests.Network;

/// <summary>How long the server keeps a client that stopped answering (amberline_enet_bridge.c, amberline_enet_wait_for_client).</summary>
public static class EnetTimeoutChecks312
{
    [Check("network.enet-a-silent-client-is-kept-for-fifteen-seconds", Serial = true)]
    public static void ASilentClientIsKeptForFifteenSeconds()
    {
        using var server = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
        using var client = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
        client.Connect("127.0.0.1", server.Port, 8);
        LeagueEnetPeer? peer = null;
        var received = 0;
        var sent = 0;
        double? dropped = null;
        // Serves both ends for a while, the client only when it answers; the server sends a reliable packet every 50 ms.
        void Run(double seconds, bool answers)
        {
            var clock = Stopwatch.StartNew();
            for (var first = sent; clock.Elapsed.TotalSeconds < seconds && dropped is null; Thread.Sleep(1))
            {
                for (var @event = server.Service(0); @event.Type != LeagueEnetEventType.None; @event = server.Service(0))
                {
                    if (@event.Type == LeagueEnetEventType.Connect) peer = @event.Peer;
                    if (@event.Type == LeagueEnetEventType.Disconnect) { dropped = clock.Elapsed.TotalSeconds; return; }
                }
                if (answers)
                    for (var @event = client.Service(0); @event.Type != LeagueEnetEventType.None; @event = client.Service(0))
                        if (@event.Type == LeagueEnetEventType.Receive) received++;
                if (peer is null || clock.ElapsedMilliseconds < (sent - first) * 50L) continue;
                peer.Send(3, new byte[16], LeagueEnetPacketFlags.Reliable);
                sent++;
            }
        }
        Run(2.0, answers: true);
        TestAssert.True(peer is not null && received > 10, $"the client connects and receives ({received})");
        Run(8.0, answers: false);
        TestAssert.True(dropped is null, $"a client silent for 8 s is still connected (dropped after {dropped} s)");
        // ENet waits twice as long before each new try: the last ones can be 8 s apart.
        for (var wait = Stopwatch.StartNew(); wait.Elapsed.TotalSeconds < 20.0 && received < sent;) Run(0.2, answers: true);
        TestAssert.True(dropped is null, $"it is there again (dropped: {dropped} s)");
        var before = received;
        Run(1.0, answers: true);
        TestAssert.True(received > before, "and receives the game again");
        Run(40.0, answers: false);
        TestAssert.True(dropped is >= 15.0, $"a client that never comes back is dropped after 15 s, not before (after {dropped} s)");
    }
}
