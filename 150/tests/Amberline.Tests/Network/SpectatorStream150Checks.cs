using System.Buffers.Binary;
using System.Text;
using Amberline.Network.Sessions;
using Amberline.Network.Spectator;
using Amberline.Tools.Diagnostics;

namespace Amberline.Tests.Network;

/// <summary>
/// 3.12 line: the spectator stream holds the packets as the 3.12 client reads them (Patch312Wire), with what Riot's streams
/// have and a player's connection has not: the loading screen's cards for every seat and every hero's gold.
/// </summary>
public static class SpectatorStream150Checks
{
    [Check("network.spectate-150-client-packets")]
    public static void ClientPackets()
    {
        var root = Directory.CreateTempSubdirectory("league-spectate-150-").FullName;
        try
        {
            var key = SpectatorChunk.NewChunkKey();
            var folder = Path.Combine(root, SpectatorRecording.FolderName);
            MatchRuntime? live = null;
            HeadlessMatch.Run(new HeadlessMatchOptions(927, Path.Combine(root, "match"), 1.65)
            {
                SpectatorStream = folder, SpectatorKey = key, SpectatorWire150 = true, OnStep = runtime => live = runtime,
            });
            var index = SpectatorRecording.Read(folder);
            var chunks = index.Chunks;
            // Stopped without a result: the stream has its end, and what was played since the last half minute.
            TestAssert.Equal(chunks.Count, index.EndChunkId, "the stream ends with its last chunk");
            TestAssert.True(chunks[^1].DurationMs is > 0 and < 29_000 && Math.Abs(chunks.Sum(chunk => chunk.DurationMs) - 99_000) < 1000, "the match to its last step");
            TestAssert.True(chunks is [{ Startup: true }, { Startup: false, DurationMs: 0 }, { DurationMs: > 29_900 and < 30_100 }, { DurationMs: > 29_900 and < 30_100 }, { DurationMs: > 29_900 and < 30_100 }, ..],
                "the loading screen, the spawn, then half a minute each");
            var stream = chunks.SelectMany(chunk => SpectatorChunkChecks.Client.Unpack(SpectatorChunkChecks.Client.Open(
                File.ReadAllBytes(SpectatorRecording.ChunkPath(folder, chunk.Id)), Encoding.ASCII.GetBytes(key)))).ToArray();
            // The roster, each seat's champion and name, its registry entry and its load, in the 3.12 client's numbers.
            foreach (var (channel, opcode, count) in new[] { (6, 0x67, 1), (6, 0x65, 10), (6, 0x66, 10), (0, 0x00, 10), (4, 0x95, 10) })
                TestAssert.Equal(count, stream.Count(packet => packet.Channel == channel && packet.Packet[0] == opcode), $"channel {channel}, 0x{opcode:X2}");
            IReadOnlyList<(float Time, byte Channel, byte[] Packet)> Open(string path) => [.. SpectatorChunkChecks.Client.Unpack(SpectatorChunkChecks.Client.Open(
                File.ReadAllBytes(path), Encoding.ASCII.GetBytes(key))).Select(packet => ((float)packet.Time, (byte)packet.Channel, packet.Packet))];
            // The start-up chunk is the loading screen only: every client gets the spawn from a keyframe, and would have each champion twice.
            TestAssert.False(Open(SpectatorRecording.ChunkPath(folder, 1)).Any(packet => packet is { Channel: 3, Packet: [0x61 or 0x4B, ..] }), "no spawn in the start-up chunk");
            // The first keyframe is the spawn, StartSpawn (0x61) first; the second is the match a minute in, told anew.
            var first = Open(SpectatorRecorder.KeyframePath(folder));
            TestAssert.Equal(string.Join('\n', Open(SpectatorRecording.ChunkPath(folder, 2)).Select(packet => Convert.ToHexString(packet.Packet))),
                string.Join('\n', first.Select(packet => Convert.ToHexString(packet.Packet))), "the spawn's chunk");
            var second = Open(SpectatorRecorder.KeyframePath(folder, 2));
            foreach (var (keyframe, time) in new[] { (first, 0f), (second, 60f) })
            {
                TestAssert.True(keyframe[0] is { Channel: 3, Packet: [0x61, ..] }, "StartSpawn first");
                TestAssert.True(keyframe.All(packet => packet.Channel == 3 && Math.Abs(packet.Time - time) < 0.1f), $"all of it at {time} s");
                TestAssert.Equal(1, keyframe.Count(packet => packet.Packet[0] == 0x5B), "StartGame");
                TestAssert.Equal(10, keyframe.Count(packet => packet.Packet[0] == 0x4B), "every champion");
            }
            // The client takes each hero's earned gold from the keyframe's HeroStats row (0x45), a float at 45, as in the 3.12.0.258 replays.
            var rows = second.Where(packet => packet.Packet[0] == 0x45).ToDictionary(packet => BinaryPrimitives.ReadUInt32LittleEndian(packet.Packet.AsSpan(1)),
                packet => BinaryPrimitives.ReadSingleLittleEndian(packet.Packet.AsSpan(45)));
            TestAssert.True(live!.World.Heroes().All(hero => rows.GetValueOrDefault(hero.NetId) >= 475f), "the gold each hero has earned");
            // Where the second keyframe takes over: at the end of the first minute, the chunk after it starts there.
            TestAssert.Equal(5, SpectatorRecorder.KeyframeChunk(2, startup: 1), "the chunk of the second minute");
            TestAssert.True(Open(SpectatorRecording.ChunkPath(folder, 4))[^1].Time <= second[0].Time && Open(SpectatorRecording.ChunkPath(folder, 5))[0].Time > second[0].Time,
                "the keyframe stands between the two chunks");
            TestAssert.False(live.Delivery.HasObserver(Amberline.Network.Replication.ReplicationObserver.SpectatorObserverId - 1), "its view has left the match");
            var purses = stream.Where(packet => packet.Channel == 3 && packet.Packet[0] == 0xE4)
                .GroupBy(packet => BinaryPrimitives.ReadUInt32LittleEndian(packet.Packet.AsSpan(5)))
                .ToDictionary(told => told.Key, told => BinaryPrimitives.ReadSingleLittleEndian(told.First().Packet.AsSpan(9)));
            foreach (var hero in live!.World.Heroes())
                TestAssert.Equal(475f, purses[hero.NetId], $"{hero.Name}'s starting purse is told first");
            // [0xC4][u32 0][sync u32][units u8 = 1][sets u8][unit u32]: the 3.12 client's replication block, with every hero's own fields.
            var owned = stream.Where(packet => packet.Channel == 3 && packet.Packet[0] == 0xC4 && packet.Packet.Length > 15 && (packet.Packet[10] & 1) != 0)
                .Select(packet => BinaryPrimitives.ReadUInt32LittleEndian(packet.Packet.AsSpan(11))).ToHashSet();
            TestAssert.True(live.World.Heroes().All(hero => owned.Contains(hero.NetId)), "every hero's gold reaches the spectator");
        }
        finally { Directory.Delete(root, recursive: true); }
    }
}
