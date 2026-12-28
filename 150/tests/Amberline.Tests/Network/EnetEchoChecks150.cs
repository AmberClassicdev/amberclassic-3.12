using System.Buffers.Binary;
using System.Diagnostics;
using Amberline.Network.Transport;

namespace Amberline.Tests.Network;

/// <summary>
/// A client that loses packets is sent its game packets twice and receives each of them once (amberline_enet_bridge.c,
/// amberline_enet_echo_keep); a client that loses none is sent nothing more.
/// </summary>
public static class EnetEchoChecks150
{
    [Check("network.enet-sends-twice-to-a-client-that-loses-packets", Serial = true)]
    public static void OnlyALossyClientGetsSecondDatagrams()
    {
        foreach (var dropEvery in new[] { 0, 5 })
        {
            using var server = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
            using var link = new PeerHealthChecks150.LossyLink(server.Port, dropEvery);
            using var client = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
            client.Connect("127.0.0.1", link.Port, 8);
            LeagueEnetPeer? peer = null;
            var reliable = new List<int>();
            var unsequenced = new List<int>();
            void Service()
            {
                for (var @event = server.Service(0); @event.Type != LeagueEnetEventType.None; @event = server.Service(0))
                    if (@event.Type == LeagueEnetEventType.Connect) peer = @event.Peer;
                for (var @event = client.Service(0); @event.Type != LeagueEnetEventType.None; @event = client.Service(0))
                    if (@event.Type == LeagueEnetEventType.Receive)
                        (@event.Channel == 4 ? unsequenced : reliable).Add(BinaryPrimitives.ReadInt32LittleEndian(@event.Payload));
            }
            var clock = Stopwatch.StartNew();
            while (peer is null && clock.ElapsedMilliseconds < 5000) Service();
            TestAssert.True(peer is not null, "the client connects");

            // One reliable and one unsequenced packet a round, for longer than the 5 s the loss is measured over.
            var sent = 0;
            for (clock.Restart(); clock.Elapsed.TotalSeconds < 9.0; sent++)
            {
                var payload = new byte[16];
                BinaryPrimitives.WriteInt32LittleEndian(payload, sent);
                peer!.Send(3, payload, LeagueEnetPacketFlags.Reliable);
                // The unsequenced one in a datagram of its own: that one has no sent time, and its second copy gets one.
                server.Flush();
                peer.Send(4, payload, LeagueEnetPacketFlags.Unsequenced);
                server.Flush();
                for (var until = Stopwatch.GetTimestamp() + Stopwatch.Frequency / 40; Stopwatch.GetTimestamp() < until; Thread.Sleep(1))
                    Service();
            }
            for (clock.Restart(); reliable.Count < sent && clock.Elapsed.TotalSeconds < 10.0; Thread.Sleep(1)) Service();

            TestAssert.True(reliable.SequenceEqual(Enumerable.Range(0, sent)), $"every reliable packet once and in order: {reliable.Count} of {sent}");
            TestAssert.Equal(unsequenced.Count, unsequenced.Distinct().Count(), "no unsequenced packet twice");
            if (dropEvery == 0)
            {
                TestAssert.Equal(0u, peer!.Echoes, "no second datagram without loss");
                TestAssert.Equal(sent, unsequenced.Count, "nothing lost without loss");
            }
            else
            {
                // One datagram in five is dropped. Sent twice, few packets lose both copies: the unsequenced ones, which ENet never sends again, show it.
                var late = unsequenced.Count(number => number >= sent - 100);
                TestAssert.True(late >= 90, $"{late} of the last 100 unsequenced packets received");
                TestAssert.True(link.Dropped > 0 && peer!.Echoes > 50, $"dropped {link.Dropped}, sent twice {peer!.Echoes}");
                NextClientStartsClean(server, peer!);
            }
        }
    }

    /// <summary>
    /// 3.12: a client that stops for a moment answers late, and ENet sends again what it had received. No packet was lost: it is not sent
    /// its packets twice.
    /// </summary>
    [Check("network.enet-late-answers-are-not-losses", Serial = true)]
    public static void ALateClientIsNotSentTwice()
    {
        using var server = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
        using var client = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
        client.Connect("127.0.0.1", server.Port, 8);
        LeagueEnetPeer? peer = null;
        var received = 0;
        var resent = 0u;
        var sent = 0;
        var clock = Stopwatch.StartNew();
        for (; clock.Elapsed.TotalSeconds < 12.0; Thread.Sleep(1))
        {
            for (var @event = server.Service(0); @event.Type != LeagueEnetEventType.None; @event = server.Service(0))
                if (@event.Type == LeagueEnetEventType.Connect) peer = @event.Peer;
            // The client stops for 0.3 s every 2 s.
            if (clock.ElapsedMilliseconds % 2000 < 1700)
                for (var @event = client.Service(0); @event.Type != LeagueEnetEventType.None; @event = client.Service(0))
                    if (@event.Type == LeagueEnetEventType.Receive) received++;
            if (peer is not null) resent = Math.Max(resent, peer.Stats.PacketsLost);
            if (peer is null || clock.Elapsed.TotalSeconds > 11.0 || clock.ElapsedMilliseconds < sent * 30L) continue;
            peer.Send(3, new byte[16], LeagueEnetPacketFlags.Reliable);
            sent++;
        }
        TestAssert.Equal(sent, received, "nothing lost");
        TestAssert.True(resent > 10, $"{resent} sent again");
        TestAssert.Equal(0u, peer!.CommandsLost, "none of them lost");
        TestAssert.Equal(0u, peer.Echoes, "not sent twice");
    }

    /// <summary>
    /// 3.12: the session number is one byte and the same on every connection. A client that takes the place of a lossy one gets nothing that was
    /// held for it, and is not sent its packets twice.
    /// </summary>
    private static void NextClientStartsClean(LeagueEnetHost server, LeagueEnetPeer before)
    {
        // Held for a second datagram when the connection ends.
        before.Send(3, new byte[16], LeagueEnetPacketFlags.Reliable);
        server.Flush();
        before.DisconnectNow();
        using var client = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.1");
        client.Connect("127.0.0.1", server.Port, 8);
        LeagueEnetPeer? peer = null;
        var received = new List<int>();
        var clock = Stopwatch.StartNew();
        for (var sent = 0; clock.ElapsedMilliseconds < 3000 && received.Count < 20; Thread.Sleep(1))
        {
            for (var @event = server.Service(0); @event.Type != LeagueEnetEventType.None; @event = server.Service(0))
                if (@event.Type == LeagueEnetEventType.Connect) peer = @event.Peer;
            for (var @event = client.Service(0); @event.Type != LeagueEnetEventType.None; @event = client.Service(0))
                if (@event.Type == LeagueEnetEventType.Receive) received.Add(BinaryPrimitives.ReadInt32LittleEndian(@event.Payload));
            if (peer is null || sent == 20) continue;
            var payload = new byte[16];
            BinaryPrimitives.WriteInt32LittleEndian(payload, 1000 + sent++);
            peer.Send(3, payload, LeagueEnetPacketFlags.Reliable);
        }
        TestAssert.True(received.SequenceEqual(Enumerable.Range(1000, 20)), $"only its own packets: {string.Join(' ', received)}");
        TestAssert.Equal(0u, peer!.Echoes, "the next client is not sent twice");
    }
}
