using System.Buffers.Binary;

namespace Amberline.Network.Protocol;

// What the 3.12 step (Patch312Wire) needs beside the 150 table.
public sealed partial class Patch150Units
{
    /// <summary>A unit of the match by its net id, null when it has none (MatchRuntimeNetwork).</summary>
    public Func<uint, Patch312Unit?>? Unit312 { get; set; }

    /// <summary>The rank, icon and Honor crests the loading screen shows for a player, by player id (MatchRuntimeNetwork).</summary>
    public Func<ulong, LoadingCard312>? LoadingCard { get; set; }

    /// <summary>The gold a hero has earned since the start, its starting gold included (mGoldTotal).</summary>
    public Func<uint, float?>? GoldTotal312 { get; set; }

    /// <summary>The share a hero takes off the duration of a crowd control (mPercentCCReduction, the tenacity of the character sheet).</summary>
    public Func<uint, float?>? Tenacity312 { get; set; }

    /// <summary>The seconds a charge of a spell takes for a caster (net id, spell name hash), 0 for a spell without charges (MatchRuntimeNetwork).</summary>
    public Func<uint, uint, float>? AmmoRecharge312 { get; set; }

    /// <summary>The match's first minions are Twisted Treeline's altars, whose record orders the client's minion table (Patch312Wire).</summary>
    public bool AltarsFirst312 { get; set; }

    // Per unit: the character and skin it was created with, and the characters pushed on it (id, name), the last one shown.
    private sealed class Characters
    {
        public string Name = "";
        public int Skin;
        public readonly List<(uint Id, string Name)> Pushed = [];
    }

    private readonly System.Collections.Concurrent.ConcurrentDictionary<uint, Characters> _characters = new();

    /// <summary>Follows the character of each unit through the 132 creation, push (0xA0) and pop (0x6B) packets.</summary>
    internal void TrackCharacter312(ReadOnlySpan<byte> p)
    {
        if (p.Length < 5) return;
        switch (p[0])
        {
            case 0x50 when p.Length > 0x97: Create(p, 5, 0x97, 0x13); break;
            case 0x81 when p.Length > 0x6B: Create(p, 5, 0x6B, 0x16); break;
            case 0x3C when p.Length >= 0xCA: Create(p, 5, 0xA6, 0xC6); break;
            case 0xA0 when p.Length > 10:
            {
                var unit = _characters.GetOrAdd(U32(p, 1), static _ => new Characters());
                var id = U32(p, 5);
                lock (unit)
                {
                    unit.Pushed.RemoveAll(held => held.Id == id);
                    unit.Pushed.Add((id, Text(p[10..])));
                }
                break;
            }
            case 0x6B when _characters.TryGetValue(U32(p, 1), out var popped):
            {
                var all = p.Length < 9;
                var id = all ? 0 : U32(p, 5);
                lock (popped) popped.Pushed.RemoveAll(held => all || held.Id == id);
                break;
            }
        }
    }

    private void Create(ReadOnlySpan<byte> p, int netIdAt, int nameAt, int skinAt)
    {
        var unit = _characters.GetOrAdd(U32(p, netIdAt), static _ => new Characters());
        lock (unit)
        {
            unit.Name = Text(p[nameAt..]);
            unit.Skin = BinaryPrimitives.ReadInt32LittleEndian(p[skinAt..]);
        }
    }

    /// <summary>
    /// The package key of the character a unit shows now, with its skin: what every SpellCastInfo of the 3.12 replays carries, for items and summoner
    /// spells too. A unit with no creation packet that names its character (a turret) takes its character in the world; no replay read has a
    /// cast of one. 0 for an unknown unit.
    /// </summary>
    internal uint CharacterPackage(uint netId)
    {
        if (_characters.TryGetValue(netId, out var unit))
            lock (unit)
            {
                var name = unit.Pushed.Count > 0 ? unit.Pushed[^1].Name : unit.Name;
                if (name.Length > 0) return Patch150Wire.CharacterPackageHash(name, Math.Max(0, unit.Skin));
            }
        return Unit312?.Invoke(netId) is { Character.Length: > 0 } known ? Patch150Wire.CharacterPackageHash(known.Character, Math.Max(0, known.Skin)) : 0;
    }

    /// <summary>The skin a unit was created with, 0 for an unknown unit.</summary>
    internal int Skin312(uint netId)
    {
        if (!_characters.TryGetValue(netId, out var unit)) return Unit312?.Invoke(netId) is { } known ? Math.Max(0, known.Skin) : 0;
        lock (unit) return Math.Max(0, unit.Skin);
    }

    private static uint U32(ReadOnlySpan<byte> p, int at) => BinaryPrimitives.ReadUInt32LittleEndian(p[at..]);

    private static string Text(ReadOnlySpan<byte> bytes)
    {
        var end = bytes.IndexOf((byte)0);
        return System.Text.Encoding.ASCII.GetString(end < 0 ? bytes : bytes[..end]);
    }
}
