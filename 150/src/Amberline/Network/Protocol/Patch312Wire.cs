using System.Buffers.Binary;
using Amberline.Core;

namespace Amberline.Network.Protocol;

/// <summary>What the 3.12 layouts carry about a unit and the 1.0.0.150 ones did not (MatchRuntimeNetwork: the match's world).</summary>
public readonly record struct Patch312Unit(Position3 Position, int Team, uint OwnerNetId, int Level, string Character, int Skin);

/// <summary>
/// Second step of the wire translation: between the 1.0.0.150 layouts <see cref="Patch150Wire"/> writes and reads and those of the
/// 3.12.0.258 client. <see cref="ToClient"/> and <see cref="FromClient"/> run both steps, so the server keeps its 1.0.0.132 layouts.
/// <para>
/// Evidence: protocole/PROTOCOLE-312.md and protocole/table (the handlers of the 3.12.0.258 executable, checked against spectator replays of the
/// same build). A comment below names what is not in them.
/// </para>
/// </summary>
public static class Patch312Wire
{
    /// <summary>Server-own number of a 3.12 client packet the 150 did not have; no handler reads it.</summary>
    public const byte UnknownClientPacket = 0xFA;

    /// <summary>
    /// C2S_UpdateGameOptions (0x46) under a number of the server's own: bit 0 of the byte at 5 is the "auto attack" option. The client sends
    /// it once when it loads and waits for no answer.
    /// </summary>
    public const byte GameOptionsOpcode = 0xFC;

    /// <summary>The SynchVersion of 3.12.</summary>
    public const int SynchVersionLength = 4360;

    /// <summary>NOT RETAIL: the SynchVersion flag that says four more players follow it, read by the changed copy of the game alone (GameTeamSize).</summary>
    public const byte MorePlayers = 0x80;

    // Interactive VO "none": 0x42 in 150, 0x4A in 3.12. The Baron and Dragon ids (0x2A, 0x2B) did not move.
    private const int NoRevealEvent = 0x4A;

    /// <summary>The 3.12 opcode of a 150 one: the enum gained 0x42, 0x46 and 0x8A (both directions).</summary>
    public static byte Opcode312(byte opcode150) => opcode150 switch
    {
        <= 0x41 => opcode150,
        <= 0x44 => (byte)(opcode150 + 1),
        <= 0x87 => (byte)(opcode150 + 2),
        <= 0xED => (byte)(opcode150 + 3),
        _ => opcode150,
    };

    /// <summary>The 150 opcode of a 3.12 one, null for a packet the 150 did not have.</summary>
    public static byte? Opcode150(byte opcode312) => opcode312 switch
    {
        <= 0x41 => opcode312,
        0x42 or 0x46 or 0x8A or > 0xF0 => null,
        <= 0x45 => (byte)(opcode312 - 1),
        <= 0x89 => (byte)(opcode312 - 2),
        _ => (byte)(opcode312 - 3),
    };

    private static bool OutsideEnum(byte channel) => channel is 0 or ChatPackets.Channel or LeagueProtocolConstants.LoadingChannel;

    /// <summary>The 3.12 bytes of a packet built in the 132 layout; null when the 3.12 client has no such packet.</summary>
    public static byte[]? ToClient(byte channel, ReadOnlySpan<byte> p, Patch150Units? units = null) =>
        p.Length > 7 && p[0] == SpellPackets.Extended312Opcode && !OutsideEnum(channel) ? Extended(p) :
        Patch150Wire.ToClient(channel, p, units) is { } bytes150 ? From150(channel, bytes150, units) : null;

    /// <summary>The 3.12 bytes of a packet in the 150 layout; null when the 3.12 client has no such packet.</summary>
    public static byte[]? From150(byte channel, byte[] p, Patch150Units? units = null)
    {
        units ??= Patch150Units.Shared;
        if (p.Length == 0) return p;
        if (channel == 0) return RegistryEntry(p);
        if (channel == ChatPackets.Channel) return ChatToClient(p);
        if (OutsideEnum(channel)) return p;
        var opcode = p[0];
        var output = opcode switch
        {
            0x0C or 0x1A => AttackSlot(p),
            0x17 => SlotSpellData(p),
            0x19 => FloatingText(p),
            0x21 => DeathRecap(p),
            0x23 => UnitPerceptionBubble(p, units),
            0x29 => AvatarInfo(p),
            0x33 => InstantStop(p),
            0x36 => SpawnPet(p, units),
            0x3A => MissileReplication(p, units),
            0x43 or 0xA0 => EventPacket(p),
            0x47 => HeroReincarnate(p),
            0x51 => SynchVersion(p, units),
            0x5B or 0x9B => Die(p),
            0x60 => CreateNeutral(p),
            0x6C => BuyItemAnswer(p),
            0x75 => ForWholeTeam((byte[])p.Clone()),
            0x7A => SpawnMinion(p, units),
            0x7D => ToolTipVars(p),
            0x85 => FxCreateGroup(p),
            0x87 => Pad(p, 13), // the last hero that hit the building, 0 in 10 of 11 deaths
            // ChangePARColorOverride is gone: the server sends SetPARState instead (SpellPackets.ResourceStateOf).
            0x90 => null,
            0x93 => p.AsSpan(0, Math.Min(p.Length, 6 + TextLength(p.AsSpan(6)) + 1)).ToArray(), // the voice's suffix ends the packet
            0x94 => ChangeCharacterData(p, units),
            0xAD => PlayAnimation(p),
            0xB2 => CastSpellAnswer(p, units),
            0xB7 => EnterVisibility(p, units),
            0xC1 => Replication(p, units),
            0xCD => SpawnLevelProp(p),
            // HandleRespawnPointUpdate: never sent in the six Dominion games recorded in 3.11 (same opcode), and the position the client reads
            // in it (three floats at 0xF, 0x9a9026) has no source.
            0xD2 => null,
            0xD5 => MinimapIcon(p),
            0xD9 => InteractiveMusic(p),
            0xE6 => CreateMonsterCamp(p, units),
            _ => (byte[])p.Clone(),
        };
        if (output is null) return null;
        output[0] = opcode == 0x47 ? (byte)0x2E : Opcode312(opcode);
        if (opcode is 0x17 or 0x83 && output.Length > 5) output[5] = SlotByte(output[5], UseSlot150, UseSlot312);
        if (opcode == 0x6D && output.Length > 13) output[13] = SlotByte(output[13], UseSlot150, UseSlot312);
        return output;
    }

    /// <summary>
    /// MusicCueCommand (command u8 @5, cue u32 @6) became S2C_InteractiveMusicCommand, 14 bytes, with a parameter u32 @0xA after them. The
    /// 3.12.0.258 handler passes commands 0, 1 and 2 to Prepare, Begin and End of that cue, and reads the parameter for command 3 only (the
    /// 3.11 replays leave it uninitialised for the others).
    /// </summary>
    private static byte[] InteractiveMusic(byte[] p)
    {
        var output = new byte[14];
        p.AsSpan(0, 10).CopyTo(output);
        return output;
    }

    /// <summary>
    /// AvatarInfo carries the 30 rune ids @5 in ascending order with the empty slots last, whatever the page's slot order: 200 of 200
    /// in the 3.12 games recorded.
    /// </summary>
    private static byte[] AvatarInfo(byte[] p)
    {
        const int first = 5, count = 30;
        var output = (byte[])p.Clone();
        if (p.Length < first + count * 4) return output;
        var runes = new uint[count];
        for (var i = 0; i < count; i++) runes[i] = BinaryPrimitives.ReadUInt32LittleEndian(p.AsSpan(first + i * 4));
        Array.Sort(runes, (a, b) => a == b ? 0 : a == 0 ? 1 : b == 0 ? -1 : a.CompareTo(b));
        for (var i = 0; i < count; i++) BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(first + i * 4), runes[i]);
        return output;
    }

    /// <summary>The 132 layout of a decrypted 3.12 client packet.</summary>
    public static byte[] FromClient(byte channel, ReadOnlySpan<byte> p) => Patch150Wire.FromClient(channel, To150(channel, p));

    /// <summary>The 150 layout of a decrypted 3.12 client packet; one the 150 did not have becomes <see cref="UnknownClientPacket"/>.</summary>
    public static byte[] To150(byte channel, ReadOnlySpan<byte> p)
    {
        var output = p.ToArray();
        if (p.Length == 0) return output;
        if (channel == ChatPackets.Channel) return ChatFromClient(p);
        if (OutsideEnum(channel)) return output;
        // SynchSimTime: 13 bytes, the server time at 5 and the client's at 9; the 150 had its client id at 5 and a 32-byte digest at the end.
        if (p[0] == 0x08 && p.Length == 13)
        {
            output = new byte[49];
            p[..5].CopyTo(output);
            p[5..].CopyTo(output.AsSpan(9));
            return output;
        }
        // An opcode past one byte travels as 0xFE with the opcode at 5.
        if (p[0] == 0xFE && p.Length == 7 && BinaryPrimitives.ReadUInt16LittleEndian(p[5..]) == 0x10A)
        {
            output[0] = ItemsPackets.UndoItemOpcode;
            return output;
        }
        output[0] = p[0] == 0x46 && p.Length >= 6 ? GameOptionsOpcode : Opcode150(p[0]) ?? UnknownClientPacket;
        if (p[0] == 0x9A && p.Length > 5) output[5] = SlotByte(p[5], UseSlot312, UseSlot150);
        return output;
    }

    // BuyItemAns: charges u8 between the count and the flags (Sightstone 4, Ruby Sightstone 5, Crystalline Flask 3 in the replays); the server's
    // packet has them after the flags, and only when there are any (ItemsPackets.BuyItem).
    private static byte[] BuyItemAnswer(byte[] p)
    {
        if (p.Length != 13) return Insert(p, 11, 1);
        (p[11], p[12]) = (p[12], p[11]);
        return p;
    }

    // ---- Channels outside the enum ----

    // Channel 0 answer (0xa17f00 reads the action byte, the client id @4 and the player id @8). Riot sends 32 bytes with a version word at 16.
    private static byte[] RegistryEntry(byte[] p)
    {
        if (p.Length != 16) return p;
        var output = Pad(p, 32);
        BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(16), 0x31200258);
        return output;
    }

    // Chat, both ways: [0x68][client id u32 @1][net id u32 @5][translated u8 @9][scope u32 @A][parameters u32 @E][text length u32 @12]
    // [32 bytes of parameters @16][text, NUL]. The server's envelope is [client id][scope][length][text, NUL].
    private const int ChatHeader = 0x36;

    private static byte[] ChatToClient(byte[] p)
    {
        if (p.Length < 13) return p;
        var output = new byte[ChatHeader + p.Length - 12];
        output[0] = 0x68;
        p.AsSpan(0, 4).CopyTo(output.AsSpan(1));
        p.AsSpan(4, 4).CopyTo(output.AsSpan(0x0A));
        p.AsSpan(8, 4).CopyTo(output.AsSpan(0x12));
        p.AsSpan(12).CopyTo(output.AsSpan(ChatHeader));
        return output;
    }

    private static byte[] ChatFromClient(ReadOnlySpan<byte> p)
    {
        if (p[0] != 0x68 || p.Length < ChatHeader) return p.ToArray();
        var output = new byte[12 + p.Length - ChatHeader];
        p.Slice(1, 4).CopyTo(output);
        p.Slice(0x0A, 4).CopyTo(output.AsSpan(4));
        p.Slice(0x12, 4).CopyTo(output.AsSpan(8));
        p[ChatHeader..].CopyTo(output.AsSpan(12));
        return output;
    }

    // The spellbook grew from 52 to 60 slots: the slot a use takes (a capture point), its last, is 0x3B where the 150 had 0x33. The spellbook code
    // (0x8f8ef7 to 0x8facfa) compares with 0x3B. The slots before it kept their numbers (0 to 50 in the replays).
    private const byte UseSlot150 = 0x33, UseSlot312 = 0x3B;

    private static byte SlotByte(byte value, byte from, byte to) => (value & 0x3F) == from ? (byte)((value & 0xC0) | to) : value;

    // ---- Server to client ----

    // The attack slot byte at 14. 3.12 has nine normal attacks (0x40 to 0x48) before the nine critical ones (0x49 on) where the 150 had four
    // (3.12 replays: 0x49 on the 3 180 critical attacks of 35 champions, 0x44 only on Jinx and Aatrox, who have a fifth attack).
    private static byte[] AttackSlot(byte[] p)
    {
        var output = (byte[])p.Clone();
        if (p.Length > 14) output[14] = p[14] switch { >= 0x44 and <= 0x47 => (byte)(p[14] + 5), 0x4A or 0x4B => (byte)(p[14] - 6), 0x4C or 0x4D => (byte)(p[14] + 1),
            0x4E => 0x46, var slot => slot };
        return output;
    }

    // Types 0 (targeting) and 1 (name) kept their numbers; the icon went from 3 to 5, the offset target from 4 to 6 with a count before the net id.
    private static byte[] SlotSpellData(byte[] p)
    {
        if (p.Length < 7) return Pad(p, 8);
        switch (p[6])
        {
            case 3:
            {
                var icon = (byte[])p.Clone();
                icon[6] = 5;
                return icon;
            }
            case 4:
            {
                // The number of units, then their ids (one id of 0: none).
                var count = (p.Length - 7) / 4;
                if (count == 1 && U32(p, 7) == 0) return [.. p.AsSpan(0, 6), 6, 0];
                var target = Insert(p, 7, 1);
                target[6] = 6;
                target[7] = (byte)count;
                return target;
            }
            default: return (byte[])p.Clone();
        }
    }

    // The type table of 3.12 (0x11a7650) has MagicCritical at 7 and EnemyCritical, OMW and Absorbed among the last ones.
    // The message is a fixed field of 128 bytes: 142 in all.
    private static byte[] FloatingText(byte[] p)
    {
        var output = Pad(p, Math.Max(p.Length, 142));
        if (p.Length > 9)
            output[9] = p[9] switch { < 7 => p[9], < 21 => (byte)(p[9] + 1), 21 => 22, 22 => 25, 23 => 26, _ => 27 };
        return output;
    }

    // [unit u32 @5][icon changes u8][icon char[64]][border changes u8][border char[64]]. The replays only change the border: "Recall", "Teleport"
    // or "Shen" while the spell lasts, then an empty name. This server sends no border.
    private static byte[] MinimapIcon(byte[] p)
    {
        var output = new byte[139];
        p.AsSpan(0, 9).CopyTo(output);
        output[9] = 1;
        p.AsSpan(9, Math.Min(64, p.Length - 9)).CopyTo(output.AsSpan(10));
        return output;
    }

    private static int TextLength(ReadOnlySpan<byte> text) => text.IndexOf((byte)0) is >= 0 and var end ? end : text.Length;

    // 150 event id -> 3.12 event id (protocole/table/evenements312.json, by name); -1 for the one 3.12 dropped.
    private static readonly short[] EventIds =
    [
        0, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33,
        35, 36, 38, 39, 40, 41, 42, 43, 44, 45, 46, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68,
        69, 70, 71, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 88, 91, 92, 93, 94, 95, 96, 97, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117,
        118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 136, 137, 138, -1, 139, 140, 141, 142, 143, 144, 145, 146,
    ];

    private static int EventId312(byte id150) => id150 < EventIds.Length ? EventIds[id150] : -1;

    private static byte[]? EventPacket(byte[] p)
    {
        if (p.Length < 6 || EventId312(p[5]) is not (>= 0 and var id)) return null;
        // World events: OnMinionsSpawn (109) and OnNexusCrystalStart (118) are 14 bytes, without the map number. The Dragon's and Baron's deaths (139 to 142, Vilemaw's 143 and 144
        // by their neighbours) are 82, with the hash of the monster's character at 70 and zeros elsewhere past the two units.
        // A unit's event (0xA0) is 11 bytes at least in every replay but The Crystal Scar's nexus and quest events (130 to 133), 10.
        var output = p[0] != 0x43 ? Pad(p, id is >= 130 and <= 133 ? 10 : 11) : id switch
        {
            109 or 118 when p.Length > 14 => p.AsSpan(0, 14).ToArray(),
            >= 139 and <= 144 => Pad(p, 82),
            _ => (byte[])p.Clone(),
        };
        if (p[0] == 0x43 && id is >= 139 and <= 142)
            BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(70), Patch150Wire.PackageHash(id <= 140 ? "Dragon" : "Worm"));
        output[5] = (byte)id;
        return output;
    }

    // Records from 0x16: [time f32][u16][event u8][source u32][31 bytes of ParamsDamage]; Patch150Wire writes no other event.
    private static byte[]? DeathRecap(byte[] p)
    {
        var output = (byte[])p.Clone();
        for (var at = 0x16; at + 6 < p.Length; at += 42)
        {
            if (EventId312(p[at + 6]) is not (>= 0 and var id)) return null;
            output[at + 6] = (byte)id;
            RecapSource(output.AsSpan(at, Math.Min(42, output.Length - at)));
        }
        return output;
    }

    // The client looks a row's name and icon up by the parent script, in the table the parent's kind names (DeathRecapSources312). The older
    // layout leaves the parent out and calls it a character: the client then searched the spell among the buff scripts and found no icon.
    // As in the 3.11 and 3.12 games recorded: the parent is the script itself, the level counts from 0 (7: none), and a basic attack has
    // no script, a parent of -1 and its attacker as the caster.
    private static void RecapSource(Span<byte> record)
    {
        if (record.Length < 42) return;
        var packed = BinaryPrimitives.ReadUInt16LittleEndian(record[40..]);
        var level = packed >> 12 & 7;
        const int spell = 0, item = 1, buff = 2, character = 3, attack = 4;
        var (kind, parentKind) = (record[27], packed & 15);
        if (parentKind == attack)
        {
            level = 7;
            BinaryPrimitives.WriteUInt32LittleEndian(record[32..], uint.MaxValue);
            record.Slice(7, 4).CopyTo(record[36..]);
        }
        else
        {
            level = kind is item or buff ? 7 : Math.Max(level - 1, 0);
            if (parentKind == character && BinaryPrimitives.ReadUInt32LittleEndian(record[32..]) == 0)
            {
                record.Slice(28, 4).CopyTo(record[32..]);
                parentKind = kind == item ? item : spell;
                if (kind == buff) record[27] = spell;
            }
        }
        BinaryPrimitives.WriteUInt16LittleEndian(record[40..], (ushort)(packed & 0xFF0 | parentKind | level << 12));
    }

    // The unit's position is new at 0x15, before the lifetime.
    private static byte[]? UnitPerceptionBubble(byte[] p, Patch150Units units)
    {
        if (p.Length < 0x21 || units.Unit312?.Invoke(U32(p, 0x11)) is not { } unit) return null;
        var output = Insert(p, 0x15, 12);
        WriteVector(output, 0x15, unit.Position);
        return ForWholeTeam(output);
    }

    // The client id at 9 of the two perception bubbles: -2 (the whole team) in every one of the replays read (the older builds send 0).
    private static byte[] ForWholeTeam(byte[] p)
    {
        if (p.Length >= 13) BinaryPrimitives.WriteInt32LittleEndian(p.AsSpan(9), -2);
        return p;
    }

    // The missile the stop destroys is new at 5. The server's 0x39 carries it after its flags when the unit had a swing.
    private static byte[] InstantStop(byte[] p)
    {
        var output = new byte[10];
        p.AsSpan(0, 5).CopyTo(output);
        if (p.Length >= 10) p.AsSpan(6, 4).CopyTo(output.AsSpan(5));
        output[9] = p.Length > 5 ? p[5] : (byte)0;
        return output;
    }

    // A packet built for the 3.12 alone: an opcode past one byte travels as 0xFE with the opcode at 5, any other takes the first byte.
    private static byte[] Extended(ReadOnlySpan<byte> p)
    {
        if (BinaryPrimitives.ReadUInt16LittleEndian(p[5..]) is var opcode && opcode <= byte.MaxValue)
            return [(byte)opcode, .. p[1..5], .. p[7..]];
        var output = p.ToArray();
        output[0] = 0xFE;
        return output;
    }

    // The team is new at 0x1E.
    private static byte[] SpawnPet(byte[] p, Patch150Units units)
    {
        var output = Insert(p, 0x1E, 4);
        var unit = units.Unit312?.Invoke(U32(p, 1)) ?? units.Unit312?.Invoke(U32(p, 5));
        BinaryPrimitives.WriteInt32LittleEndian(output.AsSpan(0x1E), unit?.Team ?? 0);
        return output;
    }

    // A speed change f32 and its duration f32 are new before the flags; 0 and FLT_MAX in the traffic of missiles that keep their speed.
    private static byte[]? MissileReplication(byte[] p, Patch150Units units)
    {
        if (p.Length < 0x66 || CastInfo(p, 0x66, units, ammo: 0) is not { } info) return null;
        var output = new byte[0x6E + info.Length];
        p.AsSpan(0, 0x65).CopyTo(output);
        BinaryPrimitives.WriteSingleLittleEndian(output.AsSpan(0x69), float.MaxValue);
        output[0x6D] = p[0x65];
        info.CopyTo(output, 0x6E);
        return output;
    }

    private static byte[]? CastSpellAnswer(byte[] p, Patch150Units units)
    {
        if (p.Length < 10 || CastInfo(p, 10, units, ammo: 1) is not { } info) return null;
        var output = new byte[10 + info.Length];
        p.AsSpan(0, 10).CopyTo(output);
        info.CopyTo(output, 10);
        return output;
    }

    // SpellCastInfo to the packet's end, 12 bytes longer: the package key of the caster's character after the caster (19), then the ammo used
    // (1 on a cast, 0 on a missile) and the ammo recharge time at the end: the seconds a charge of the slot takes, from which the client runs the
    // slot's clock itself (AkaliShadowDance, BantamTrap, MissileBarrage, H28GEvolutionTurret, ViE), 0 for every other spell.
    private static byte[]? CastInfo(byte[] p, int at, Patch150Units units, int ammo)
    {
        const int casterAt = 15, packageAt = 19;
        var length = p.Length - at;
        if (length < packageAt) return null;
        var output = new byte[length + 12];
        p.AsSpan(at, packageAt).CopyTo(output);
        BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(packageAt), units.CharacterPackage(U32(p, at + casterAt)));
        p.AsSpan(at + packageAt).CopyTo(output.AsSpan(packageAt + 4));
        BinaryPrimitives.WriteInt32LittleEndian(output.AsSpan(length + 4), ammo);
        if (ammo != 0) BinaryPrimitives.WriteSingleLittleEndian(output.AsSpan(length + 8), units.AmmoRecharge312?.Invoke(U32(p, at + casterAt), U32(p, at + 2)) ?? 0f);
        if (output.Length >= 98) output[^25] = SlotByte(output[^25], UseSlot150, UseSlot312);
        BinaryPrimitives.WriteUInt16LittleEndian(output, (ushort)output.Length);
        return output;
    }

    // [x][y][z][resource] -> HeroReincarnateAlive [x][z][resource]: the only form in the traffic of a respawn.
    private static byte[]? HeroReincarnate(byte[] p)
    {
        if (p.Length < 21) return null;
        var output = new byte[17];
        p.AsSpan(0, 9).CopyTo(output);
        p.AsSpan(13, 8).CopyTo(output.AsSpan(9));
        return output;
    }

    // Twelve entries of 181 bytes (150: 165), the version, the mode, then 1 794 bytes the server leaves empty but for the last word (404 in
    // every replay). The flags byte is 0x0D in every replay. Entry: the 150's up to 0x97, a rank char[16], skin, bot difficulty and icon i32,
    // then the Honor crests an ally sees (@0xB3: 1, 2 and 4) and those an opponent sees (@0xB4: 8). Twenty replays carry the ranks but DIAMOND,
    // real icon ids, and the crests 4 and 8 alone; bits 1 and 2 are the AIR client's.
    private static byte[] SynchVersion(byte[] p, Patch150Units units)
    {
        const int entries = 0x0A, from = 165, to = 181, version = 0x886, length = 4492, players = RosterLimits.SynchVersionPlayers;
        var extra = (p.Length - length) / from;
        if (extra < 0 || p.Length != length + extra * from) return (byte[])p.Clone();
        var output = new byte[SynchVersionLength + extra * to];
        p.AsSpan(0, entries).CopyTo(output);
        output[5] = (byte)(0x0D | (extra > 0 ? MorePlayers : 0));
        for (var index = 0; index < players + extra; index++)
        {
            var source = p.AsSpan(index < players ? entries + index * from : length + (index - players) * from, from);
            var target = output.AsSpan(index < players ? entries + index * to : SynchVersionLength + (index - players) * to, to);
            source[..0x97].CopyTo(target);
            var empty = BinaryPrimitives.ReadUInt64LittleEndian(source) == ulong.MaxValue;
            source.Slice(0x9B, 4).CopyTo(target[0xA7..]);
            var card = empty ? default : units.LoadingCard?.Invoke(BinaryPrimitives.ReadUInt64LittleEndian(source)) ?? default;
            if (!empty) System.Text.Encoding.ASCII.GetBytes(card.Rank ?? LoadingCard312.Ranks[0]).CopyTo(target[0x97..]);
            BinaryPrimitives.WriteInt32LittleEndian(target[0xAF..], empty ? -1 : card.IconId);
            target[0xB3] = (byte)(card.Badges & LoadingCard312.AllyBadges);
            target[0xB4] = (byte)(card.Badges & LoadingCard312.OpponentBadges);
        }
        p.AsSpan(entries + 12 * from, 256 + 128).CopyTo(output.AsSpan(version));
        BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(0x1104), 404);
        return output;
    }

    // [killer][damage type u8 @9][source u8 @A][duration @B][zombie @F] -> [killer][damage type u8 @9][3 unread][source u32 @D][duration @11][zombie @15].
    private static byte[] Die(byte[] p)
    {
        var output = new byte[23];
        p.AsSpan(0, 10).CopyTo(output);
        output[0x0D] = p[0x0A];
        p.AsSpan(0x0B, 4).CopyTo(output.AsSpan(0x11));
        output[0x15] = (byte)(p[0x0F] != 0 ? 1 : 0);
        return output;
    }

    // The camp's BuffSide and RevealEvent come from the map's level script, as in 150; the 3.12 one gives the sides the replays carry.
    private static byte[] CreateNeutral(byte[] p)
    {
        var output = Pad(p, 335);
        if (BinaryPrimitives.ReadInt32LittleEndian(p.AsSpan(0x146)) == Patch150Wire.NoRevealEvent)
            BinaryPrimitives.WriteInt32LittleEndian(output.AsSpan(0x146), NoRevealEvent);
        BinaryPrimitives.WriteInt32LittleEndian(output.AsSpan(0x14A), 1);
        return output;
    }

    // Same 84 bytes: camp @0x51, reveal event @0x52, side @0x53.
    private static byte[] CreateMonsterCamp(byte[] p, Patch150Units units)
    {
        var output = (byte[])p.Clone();
        if (p.Length < 0x54) return output;
        if (p[0x52] == Patch150Wire.NoRevealEvent)
        {
            var reveal = units.CampOf(p[0x51]).RevealEvent;
            output[0x52] = (byte)(reveal == Patch150Wire.NoRevealEvent ? NoRevealEvent : reveal);
        }
        output[0x53] = (byte)units.CampOf(p[0x51]).BuffSide;
        return output;
    }

    // The owner is new at 9 and the level u16 at the end.
    private static byte[] SpawnMinion(byte[] p, Patch150Units units)
    {
        if (p.Length != 168) return (byte[])p.Clone();
        var output = Pad(Insert(p, 9, 4), 174);
        var unit = units.Unit312?.Invoke(U32(p, 5));
        BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(9), unit?.OwnerNetId ?? 0);
        BinaryPrimitives.WriteUInt16LittleEndian(output.AsSpan(0xAC), (ushort)Math.Max(1, unit?.Level ?? 1));
        return output;
    }

    // Two more floats per entry (five instead of three); the server's own packet holds them after its rows when a script wrote them.
    private static byte[]? ToolTipVars(byte[] p)
    {
        const int from = 17, to = 25, more = to - from;
        var count = p.Length < 7 ? 0 : BinaryPrimitives.ReadUInt16LittleEndian(p.AsSpan(5));
        var five = p.Length == 7 + count * to;
        if (!five && p.Length != 7 + count * from) return null;
        var output = new byte[7 + count * to];
        p.AsSpan(0, 7).CopyTo(output);
        for (var index = 0; index < count; index++)
        {
            p.AsSpan(7 + index * from, from).CopyTo(output.AsSpan(7 + index * to));
            if (five) p.AsSpan(7 + count * from + index * more, more).CopyTo(output.AsSpan(7 + index * to + from));
        }
        return output;
    }

    /// <summary>Bytes of one effect of an FXCreateGroup in 3.12 (56 in 150): a float is new at the end, 1 in the traffic.</summary>
    public const int EffectLength = 60;

    private static byte[]? FxCreateGroup(byte[] p)
    {
        const int header = 19, effect150 = 56;
        if (p.Length < 6) return null;
        var output = new List<byte>(p.Length + 64);
        output.AddRange(p.AsSpan(0, 6));
        var at = 6;
        Span<byte> one = stackalloc byte[4];
        BinaryPrimitives.WriteSingleLittleEndian(one, 1f);
        for (var group = 0; group < p[5]; group++)
        {
            if (at + header > p.Length) return null;
            var count = p[at + header - 1];
            output.AddRange(p.AsSpan(at, header));
            at += header;
            for (var index = 0; index < count; index++, at += effect150)
            {
                if (at + effect150 > p.Length) return null;
                output.AddRange(p.AsSpan(at, effect150));
                output.AddRange(one);
            }
        }
        return at == p.Length ? output.ToArray() : null;
    }

    // The skin i32 is new at 0xA. LevelPropPackets.Create leaves it in the last four bytes of the PropName field, which the client does not read.
    private static byte[] SpawnLevelProp(byte[] p)
    {
        var output = Insert(p, 10, 4);
        if (p.Length != LevelPropPackets.CreateLength - 2) return output;
        output.AsSpan(output.Length - 4).CopyTo(output.AsSpan(10));
        output.AsSpan(output.Length - 4).Clear();
        return output;
    }

    // The skin is new at 0xA: -1 in the traffic, except Udyr's stances (his own skin: 0 in 536 pushes, 3 in the replay with Spirit Guard Udyr) and
    // Lulu's polymorphs (her skin: LuluSquill 0, LuluCupcake 1; LuluKitty 2 follows the same rule, not seen).
    private static byte[] ChangeCharacterData(byte[] p, Patch150Units units)
    {
        var nul = p.AsSpan(10).IndexOf((byte)0);
        if (nul >= 0 && p.Length == 10 + nul + 1 + 4)
        {
            var named = Insert(p[..(10 + nul + 1)], 10, 4);
            p.AsSpan(p.Length - 4).CopyTo(named.AsSpan(10));
            return named;
        }
        var output = Insert(p, 10, 4);
        var name = p.AsSpan(10);
        var skin = name.StartsWith("Udyr"u8) ? units.Skin312(BinaryPrimitives.ReadUInt32LittleEndian(p.AsSpan(1)))
            : name.StartsWith("LuluSquill"u8) ? 0
            : name.StartsWith("LuluCupcake"u8) ? 1
            : name.StartsWith("LuluKitty"u8) ? 2
            : -1;
        BinaryPrimitives.WriteInt32LittleEndian(output.AsSpan(10), skin);
        return output;
    }

    // A float is new at 0xD (always 0). The flags were renumbered (handler 0xa70270): lock 0x20 -> 1, 0x200 -> 2, no blend 0x80 -> 4; the loop
    // bit (1) has none. 0x1000 and 0x2000 are this server's names for the bits 0x10 and 8 of the
    // replays (SpellPackets.PlayRiot312Bit16, PlayRiot312Bit8).
    private static byte[] PlayAnimation(byte[] p)
    {
        var output = Insert(p, 13, 4);
        var flags = U32(p, 5);
        BinaryPrimitives.WriteUInt32LittleEndian(output.AsSpan(5),
            ((flags & 0x20) != 0 ? 1u : 0) | ((flags & 0x200) != 0 ? 2u : 0) | ((flags & 0x80) != 0 ? 4u : 0) |
            ((flags & SpellPackets.PlayRiot312Bit16) != 0 ? 0x10u : 0) | ((flags & SpellPackets.PlayRiot312Bit8) != 0 ? 8u : 0));
        return output;
    }

    // Body after the nested packets: [items u8, n x 7][shield u8 0][character entries u32 n][look-at: net id u32, type u8, vec3][movement].
    // An entry: [length u32][name][skin i32][flags u8][stack id u32], the fields of ChangeCharacterData. Riot's server names every character pushed on
    // the unit in each reveal (3.11 and 3.12 replays: Shyvana's dragon, Udyr's stances, Rammus's balls, Zed's shadows): the client's stack
    // becomes the reveal's.
    // 150: [items][look-at u8, vec3 when not 0][character entries u32][movement]. A building keeps its single byte.
    private static byte[]? EnterVisibility(byte[] p, Patch150Units units)
    {
        var pushes = VisionPackets.TakeCharacterStack(ref p);
        if (p.Length < 7) return (byte[])p.Clone();
        var header = BinaryPrimitives.ReadUInt16LittleEndian(p.AsSpan(5));
        var end = 7 + (header & 0x7FF);
        if (end > p.Length) return null;
        var inner = new List<byte>();
        for (var at = 7; at < end;)
        {
            var size = BinaryPrimitives.ReadUInt16LittleEndian(p.AsSpan(at));
            if (at + 2 + size > end) return null;
            if (From150(LeagueProtocolConstants.CombatChannel, p.AsSpan(at + 2, size).ToArray(), units) is { } packet)
            {
                inner.Add((byte)packet.Length);
                inner.Add((byte)(packet.Length >> 8));
                inner.AddRange(packet);
            }
            at += 2 + size;
        }
        var output = new List<byte>(p.Length + 32);
        output.AddRange(p.AsSpan(0, 5));
        output.Add((byte)inner.Count);
        output.Add((byte)(inner.Count >> 8));
        output.AddRange(inner);
        if (p.Length - end <= 1)
        {
            output.AddRange(p.AsSpan(end));
            return output.ToArray();
        }
        var lookAt = end + 1 + p[end] * 7;
        if (lookAt >= p.Length) return null;
        var entries = lookAt + (p[lookAt] != 0 ? 13 : 1);
        if (entries + 4 > p.Length || U32(p, entries) != 0) return null;
        output.AddRange(p.AsSpan(end, lookAt - end));
        output.Add(0);
        var stack = pushes.Select(push => ToClient(LeagueProtocolConstants.CombatChannel, push, units)).OfType<byte[]>().ToArray();
        output.AddRange(BitConverter.GetBytes(stack.Length));
        foreach (var push in stack)
        {
            // [0x97][net id][stack id u32 @5][flags u8 @9][skin i32 @0xA][name, NUL @0xE]
            var name = push.AsSpan(14, push.Length - 15);
            output.AddRange(BitConverter.GetBytes(name.Length));
            output.AddRange(name);
            output.AddRange(push.AsSpan(10, 4));
            output.Add(push[9]);
            output.AddRange(push.AsSpan(5, 4));
        }
        output.AddRange(new byte[4 + 1]);
        if (p[lookAt] != 0) output.AddRange(p.AsSpan(lookAt + 1, 12));
        else
        {
            var forward = new byte[12];
            BinaryPrimitives.WriteSingleLittleEndian(forward.AsSpan(8), 1f);
            output.AddRange(forward);
        }
        output.AddRange(p.AsSpan(entries + 4));
        return output.ToArray();
    }

    // ---- Replication (150 0xC1, 3.12 0xC4) ----
    //
    // Same header; each set is [bits u32][length u8][values], a float as FF for 0, FE and 4 bytes when its first byte is FE or FF, else 4 bytes,
    // an integer as a 7-bit varint. Tables: protocole/outils/replication312.py (the AddVar calls of the executable).

    // Bits of the integer fields of each 3.12 table; every other field is a float.
    private static uint IntegerFields(Patch150Wire.UnitKind kind, int set) => (kind, set) switch
    {
        (Patch150Wire.UnitKind.Hero, 0) => 0x3C,
        (Patch150Wire.UnitKind.Hero, 1) => 0xF,
        (Patch150Wire.UnitKind.Hero, 3) => 0x1E000,
        (Patch150Wire.UnitKind.Minion, 1) => 0x780,
        (Patch150Wire.UnitKind.Minion or Patch150Wire.UnitKind.LevelProp, 3) => 0x30,
        (Patch150Wire.UnitKind.Turret, 1) => 0x3C,
        (Patch150Wire.UnitKind.Turret or Patch150Wire.UnitKind.Building, 5) => 0x3,
        (Patch150Wire.UnitKind.Building, 1) => 0x2,
        (Patch150Wire.UnitKind.LevelProp, 1) => 0x4,
        _ => 0,
    };

    // The 3.12 (set, bit) of a 150 field. Hero: mGoldTotal is new at 1 of set 0. Minion set 1: health, lifetime then resource. Turret: health
    // went to set 3, its resource is new at the start of set 1.
    private static (int Set, int Bit) Field312(Patch150Wire.UnitKind kind, int set, int bit) => (kind, set) switch
    {
        (Patch150Wire.UnitKind.Hero, 0) => (0, bit == 0 ? 0 : bit + 1),
        (Patch150Wire.UnitKind.Minion, 1) => (1, bit switch { 1 => 6, 2 => 1, 3 => 5, 4 => 2, 5 => 3, 6 => 4, _ => bit }),
        (Patch150Wire.UnitKind.Turret, 1) => bit <= 1 ? (3, bit) : (1, bit),
        (Patch150Wire.UnitKind.Turret, 3) => (3, bit + 2),
        _ => (set, bit),
    };

    // A minion whose record sets Minion*AlwaysUpdatePAR (new in 3.12) registers its resource at the start of set 3 instead of set 1. The client has
    // one table for all its minions, filled as they are created, where a field keeps the place it first took. Only the two altars of Twisted
    // Treeline set the key, and they are the first minions of the match: every minion of that map follows their table, and the resource
    // of any other minion comes after the last field of set 1.
    internal static bool IsAltar(string? character) => character is not null &&
        (character.Equals("TT_Buffplat_L", StringComparison.OrdinalIgnoreCase) || character.Equals("TT_Buffplat_R", StringComparison.OrdinalIgnoreCase));

    private static (int Set, int Bit) AltarTable((int Set, int Bit) field, bool altar) => field switch
    {
        (1, 5 or 6) => altar ? (3, field.Bit - 5) : (1, field.Bit + 15),
        (1, > 6) => (1, field.Bit - 2),
        (3, _) => (3, field.Bit + 2),
        _ => field,
    };

    // Bit 22 of a unit's ActionState is new in 3.12: the client's mouse never picks a unit without it (no hover, no selection, no target for a
    // spell). It is set in all 85 000 or so values of the five replays read, whatever the unit's state.
    private const uint Selectable = 1u << 22;

    private static int ActionStateBit(Patch150Wire.UnitKind kind, bool altarTable) => kind switch
    {
        Patch150Wire.UnitKind.Hero => 0,
        Patch150Wire.UnitKind.Minion => altarTable ? 5 : 7,
        Patch150Wire.UnitKind.Turret => 2,
        _ => -1,
    };

    // The client reads the sets in the order of the bits 0x01, 0x02, 0x04, 0x08, 0x20, 0x10, as the 150 one.
    private static readonly int[] SetOrder = [0, 1, 2, 3, 5, 4];

    private static byte[]? Replication(byte[] p, Patch150Units units)
    {
        if (p.Length < 10) return null;
        var output = new List<byte>(p.Length);
        output.AddRange(p.AsSpan(0, 10));
        var written = 0;
        var at = 10;
        for (var entry = 0; entry < p[9]; entry++)
        {
            if (at + 5 > p.Length) return null;
            var setMaps = p[at];
            var netId = U32(p, at + 1);
            at += 5;
            var kind = units.KindOf(netId);
            var altarTable = kind == Patch150Wire.UnitKind.Minion && units.AltarsFirst312;
            var altar = altarTable && IsAltar(units.Unit312?.Invoke(netId)?.Character);
            var sets = new SortedDictionary<int, uint>[6];
            for (var set = 0; set < 6; set++) sets[set] = new SortedDictionary<int, uint>();
            foreach (var set in SetOrder)
            {
                if ((setMaps & (1 << set)) == 0) continue;
                if (at + 4 > p.Length) return null;
                var mask = U32(p, at);
                at += 4;
                for (var bit = 0; bit < 32; bit++)
                {
                    if ((mask & (1u << bit)) == 0) continue;
                    if (at + 4 > p.Length) return null;
                    var (set312, bit312) = altarTable ? AltarTable(Field312(kind, set, bit), altar) : Field312(kind, set, bit);
                    if (bit312 < 32) sets[set312][bit312] = U32(p, at);
                    at += 4;
                }
            }
            // A unit of no known class has no table to encode its fields with.
            if (kind == Patch150Wire.UnitKind.Other) continue;
            if (kind == Patch150Wire.UnitKind.Hero && sets[0].TryGetValue(0, out _) && units.GoldTotal312?.Invoke(netId) is { } total)
                sets[0][1] = BitConverter.SingleToUInt32Bits(total);
            // mPercentCCReduction, new in 3.12, is 29 of set 1, after mPercentSpellVampMod.
            if (kind == Patch150Wire.UnitKind.Hero && sets[1].ContainsKey(28) && units.Tenacity312?.Invoke(netId) is { } tenacity)
                sets[1][29] = BitConverter.SingleToUInt32Bits(tenacity);
            if (sets[1].TryGetValue(ActionStateBit(kind, altarTable), out var state)) sets[1][ActionStateBit(kind, altarTable)] = state | Selectable;
            if (WriteUnit(output, netId, kind, sets, altarTable)) written++;
        }
        if (written == 0) return null;
        output[9] = (byte)written;
        return output.ToArray();
    }

    private static bool WriteUnit(List<byte> output, uint netId, Patch150Wire.UnitKind kind, SortedDictionary<int, uint>[] sets,
        bool altarTable)
    {
        byte setMaps = 0;
        for (var set = 0; set < 6; set++)
            if (sets[set].Count > 0) setMaps |= (byte)(1 << set);
        if (setMaps == 0) return false;
        output.Add(setMaps);
        AddU32(output, netId);
        foreach (var set in SetOrder)
        {
            if (sets[set].Count == 0) continue;
            uint mask = 0;
            var values = new List<byte>();
            var integers = IntegerFields(kind, set);
            if (altarTable) integers = set == 3 ? integers << 2 : integers >> 2;
            foreach (var (bit, value) in sets[set])
            {
                mask |= 1u << bit;
                if ((integers & (1u << bit)) != 0) AddVarint(values, value);
                else AddFloat(values, value);
            }
            AddU32(output, mask);
            output.Add((byte)values.Count);
            output.AddRange(values);
        }
        return true;
    }

    private static void AddVarint(List<byte> output, uint value)
    {
        for (; value > 0x7F; value >>= 7) output.Add((byte)(value | 0x80));
        output.Add((byte)value);
    }

    private static void AddFloat(List<byte> output, uint bits)
    {
        if (bits == 0)
        {
            output.Add(0xFF);
            return;
        }
        if ((byte)bits >= 0xFE) output.Add(0xFE);
        AddU32(output, bits);
    }

    // ---- Helpers ----

    private static void AddU32(List<byte> output, uint value)
    {
        for (var shift = 0; shift < 32; shift += 8) output.Add((byte)(value >> shift));
    }

    private static uint U32(byte[] p, int at) => BinaryPrimitives.ReadUInt32LittleEndian(p.AsSpan(at));

    private static void WriteVector(byte[] output, int at, Position3 position)
    {
        BinaryPrimitives.WriteSingleLittleEndian(output.AsSpan(at), (float)position.X);
        BinaryPrimitives.WriteSingleLittleEndian(output.AsSpan(at + 4), (float)position.Y);
        BinaryPrimitives.WriteSingleLittleEndian(output.AsSpan(at + 8), (float)position.Z);
    }

    private static byte[] Pad(byte[] p, int length)
    {
        var output = new byte[Math.Max(length, p.Length)];
        p.CopyTo(output, 0);
        return output;
    }

    private static byte[] Insert(byte[] p, int at, int count)
    {
        if (at > p.Length) return Pad(p, p.Length + count);
        var output = new byte[p.Length + count];
        p.AsSpan(0, at).CopyTo(output);
        p.AsSpan(at).CopyTo(output.AsSpan(at + count));
        return output;
    }
}
