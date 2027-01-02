using System.Buffers.Binary;
using System.Text;
using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Network.Protocol;
using Amberline.Simulation.Combat;
using Amberline.Simulation.Maps;

namespace Amberline.Tests.Network;

/// <summary>The 3.12.0.258 step of the wire translation (Patch312Wire): layouts and values read in the replays of that build.</summary>
public static class Patch312WireChecks
{
    private const uint Hero = 0x40000019;

    private static uint U32(byte[] p, int at) => BinaryPrimitives.ReadUInt32LittleEndian(p.AsSpan(at));

    private static byte[] Blank(byte opcode, int length)
    {
        var packet = new byte[length];
        packet[0] = opcode;
        for (var index = 1; index < length; index++) packet[index] = (byte)(index & 0x7F);
        return packet;
    }

    [Check("protocol.312-opcodes")]
    public static void OpcodesRenumber()
    {
        for (var opcode = 0; opcode <= 0xED; opcode++)
            TestAssert.Equal((byte)opcode, Patch312Wire.Opcode150(Patch312Wire.Opcode312((byte)opcode))!.Value, $"0x{opcode:X2} and back");
        foreach (var added in new byte[] { 0x42, 0x46, 0x8A, 0xF1, 0xFE })
            TestAssert.True(Patch312Wire.Opcode150(added) is null, $"0x{added:X2} is new in 3.12");
        TestAssert.Equal((byte)0xC4, Patch312Wire.Opcode312(0xC1), "OnReplication");
        TestAssert.Equal((byte)0x4B, Patch312Wire.Opcode312(0x49), "CreateHero");
    }

    [Check("protocol.312-avatar-info-rune-order")]
    public static void AvatarInfoSortsRunes()
    {
        var packet = new byte[535];
        packet[0] = 0x29;
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(1), Hero);
        // Marks, seals, glyphs with one empty slot, quintessences: the page's slot order.
        uint[] slots = [.. Enumerable.Repeat(5245u, 9), .. Enumerable.Repeat(5317u, 9), .. Enumerable.Repeat(5289u, 8), 0, 5335, 5335, 5335];
        for (var i = 0; i < 30; i++) BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(5 + i * 4), slots[i]);
        for (var i = 125; i < 535; i++) packet[i] = (byte)i;
        var wire = Patch312Wire.From150(3, packet)!;
        uint[] expected = [.. Enumerable.Repeat(5245u, 9), .. Enumerable.Repeat(5289u, 8), .. Enumerable.Repeat(5317u, 9), 5335, 5335, 5335, 0];
        TestAssert.Equal(expected, Enumerable.Range(0, 30).Select(i => U32(wire, 5 + i * 4)).ToArray(), "rune ids ascending, empty last");
        TestAssert.True(wire.AsSpan(125).SequenceEqual(packet.AsSpan(125)) && wire.AsSpan(0, 5).SequenceEqual(packet.AsSpan(0, 5)), "the rest kept");
    }

    [Check("protocol.312-death-recap-parents")]
    public static void DeathRecapNamesTheParent()
    {
        // One record in the 150 layout: kind, script, parent, caster and the packed parent kind, team, type and level.
        static byte[] Row(byte kind, uint script, uint parent, uint caster, ushort packed)
        {
            var packet = new byte[0x16 + 42];
            packet[0] = 0x21;
            packet[0x12] = 1;
            packet[0x16 + 6] = 14;
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(0x16 + 7), Hero);
            packet[0x16 + 27] = kind;
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(0x16 + 28), script);
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(0x16 + 32), parent);
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(0x16 + 36), caster);
            BinaryPrimitives.WriteUInt16LittleEndian(packet.AsSpan(0x16 + 40), packed);
            return Patch312Wire.From150(3, packet)!;
        }
        static (byte Kind, uint Script, uint Parent, uint Caster, int Packed) Read(byte[] p) =>
            (p[0x16 + 27], U32(p, 0x16 + 28), U32(p, 0x16 + 32), U32(p, 0x16 + 36), BinaryPrimitives.ReadUInt16LittleEndian(p.AsSpan(0x16 + 40)));

        TestAssert.Equal(((byte)0, 5u, 5u, Hero, 0x2010), Read(Row(0, 5, 0, Hero, 0x3013)), "a spell of rank 3 is its own parent");
        TestAssert.Equal(((byte)1, 5u, 5u, Hero, 0x7001), Read(Row(1, 5, 0, Hero, 0x0003)), "an item");
        TestAssert.Equal(((byte)0, 5u, 5u, Hero, 0x7000), Read(Row(2, 5, 0, Hero, 0x0003)), "a buff's script counts as a spell");
        TestAssert.Equal(((byte)0, 5u, 6u, Hero, 0x7003), Read(Row(2, 5, 6, Hero, 0x0003)) with { Kind = 0 }, "a passive keeps its character script");
        TestAssert.Equal(((byte)4, 0u, uint.MaxValue, Hero, 0x7214), Read(Row(4, 0, 0, 0, 0x0214)), "a basic attack");
    }

    [Check("protocol.312-death-recap-sources")]
    public static void DeathRecapNamesEveryScript()
    {
        static (DeathRecapEventSource, uint) Shown(string champion, string script, DeathRecapOrigin? known = null)
        {
            var hero = new Entity(Hero, EntityKind.Hero, UnitType.Hero, Team.Order, new Position2(0, 0)) { ChampionName = champion };
            var origin = DeathRecapSources312.Of(hero, script, known)!.Value;
            TestAssert.True(origin.IsSafeForSource(hero, DeathRecapSourceType.Hero), $"{script} has its row");
            return (origin.Row!.Value.ParentKind, origin.Row.Value.Parent);
        }
        static uint Hash(string name) => ProtocolEncoding.HashString(name);
        TestAssert.Equal((DeathRecapEventSource.Spell, Hash("RunePrison")), Shown("Ryze", "RunePrison"), "a spell");
        TestAssert.Equal((DeathRecapEventSource.Spell, Hash("GarenE")), Shown("Garen", "GarenE", DeathRecapOrigin.Unclassified),
            "a spell whose frame lost its rank");
        TestAssert.Equal((DeathRecapEventSource.Spell, Hash("ZedMarker")), Shown("Zed", "CharScriptZed"), "a hit of the character's script");
        TestAssert.Equal((DeathRecapEventSource.Character, Hash("CharScriptAkali")), Shown("Akali", "AkaliTwinAP"), "a passive");
        TestAssert.Equal((DeathRecapEventSource.Item, Hash("3068")), Shown("Garen", "SunfireCloakParticle"), "an item");
        TestAssert.Equal((DeathRecapEventSource.Item, Hash("3100")), Shown("Diana", "3100"), "an item's own script");
        TestAssert.Equal((DeathRecapEventSource.BasicAttack, Hash("MalzaharVoidlingBasicAttack")), Shown("Malzahar", "MalzaharVoidlingBasicAttack"),
            "a pet's swing");
    }

    [Check("protocol.312-replication-values")]
    public static void ReplicationEncodesByType()
    {
        var units = new Patch150Units();
        units.Remember(Hero, Patch150Wire.UnitKind.Hero);
        units.GoldTotal312 = _ => 475f;
        // Set 0: gold (0) and a cast mask (1, an integer); 3.12 puts mGoldTotal at 1.
        var packet = new byte[10 + 5 + 4 + 8];
        packet[0] = 0xC1;
        packet[9] = 1;
        packet[10] = 1;
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(11), Hero);
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(15), 3);
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(23), 1024);
        var wire = Patch312Wire.From150(3, packet, units)!;
        TestAssert.Equal((byte)0xC4, wire[0]);
        TestAssert.Equal(7u, U32(wire, 15), "gold, total gold and the mask");
        TestAssert.Equal((byte)7, wire[19], "the set's length");
        TestAssert.Equal("FF0080ED438008", Convert.ToHexString(wire.AsSpan(20)), "0 as FF, 475 whole, 1024 as a varint");
        // The hero's set 1: the tenacity (29, new in 3.12) goes with the spell vamp (28).
        units.Tenacity312 = _ => 0.35f;
        var stats = new byte[10 + 5 + 4 + 4];
        packet.AsSpan(0, 15).CopyTo(stats);
        stats[10] = 2;
        BinaryPrimitives.WriteUInt32LittleEndian(stats.AsSpan(15), 1u << 28);
        wire = Patch312Wire.From150(3, stats, units)!;
        TestAssert.Equal(3u << 28, U32(wire, 15), "spell vamp and tenacity");
        TestAssert.Equal("FF3333B33E", Convert.ToHexString(wire.AsSpan(20)), "0 as FF, 0.35 whole");
        // A unit of no known class has no table.
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(11), Hero + 1);
        TestAssert.True(Patch312Wire.From150(3, packet, units) is null, "nothing left to send");
    }

    [Check("protocol.312-altar-resource-is-in-set-3")]
    public static void AltarsKeepTheirResourceInSet3()
    {
        const uint altar = 0x40030000;
        using var stream = new MemoryStream();
        using var writer = new BinaryWriter(stream);
        writer.Write([0xC1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0x0A]);
        writer.Write(altar);
        writer.Write(0x8Bu); // health, resource, its maximum, the action state
        foreach (var value in (float[])[1, 40000, 60000]) writer.Write(value);
        writer.Write(300u);
        writer.Write(4u); // move speed
        writer.Write(325f);
        var packet = stream.ToArray();
        TestAssert.Equal("0A0000034021000000080000803FAC828002130000000C00606A4700401C470080A243", Sets("TT_Buffplat_L"), "an altar");
        TestAssert.Equal("0A00000340E1000000100000803F00606A4700401C47AC82800204000000040080A243", Sets("SightWard", false), "a minion of another map");
        TestAssert.Equal("0A0000034021003000100000803FAC82800200606A4700401C4710000000040080A243", Sets("SightWard"), "a minion that shares their table");

        string Sets(string character, bool altars = true)
        {
            var units = new Patch150Units { Unit312 = _ => new Patch312Unit(default, 300, 0, 1, character, 0), AltarsFirst312 = altars };
            units.Remember(altar, Patch150Wire.UnitKind.Minion);
            return Convert.ToHexString(Patch312Wire.From150(3, packet, units)!.AsSpan(10));
        }
    }

    [Check("protocol.312-cast-info-names-the-character-shown")]
    public static void CastInfoCarriesTheCasterPackage()
    {
        var units = new Patch150Units();
        var create = new byte[0xBF];
        create[0] = 0x50;
        BinaryPrimitives.WriteUInt32LittleEndian(create.AsSpan(5), Hero);
        create[0x13] = 2;
        Encoding.ASCII.GetBytes("Quinn").CopyTo(create, 0x97);
        units.TrackCharacter312(create);
        var cast = Blank(0xB2, 10 + 86);
        BinaryPrimitives.WriteUInt32LittleEndian(cast.AsSpan(10 + 15), Hero);
        var wire = Patch312Wire.From150(3, cast, units)!;
        TestAssert.Equal(10 + 98, wire.Length);
        TestAssert.Equal(98, (int)BinaryPrimitives.ReadUInt16LittleEndian(wire.AsSpan(10)), "its own length");
        TestAssert.Equal(Patch150Wire.CharacterPackageHash("Quinn", 2), U32(wire, 10 + 19));
        TestAssert.True(wire.AsSpan(10 + 23, 86 - 19).SequenceEqual(cast.AsSpan(10 + 19)), "the rest moved by four");
        TestAssert.Equal(1u, U32(wire, wire.Length - 8), "one ammo");
        TestAssert.Equal(0u, U32(wire, wire.Length - 4), "no recharge");
        BinaryPrimitives.WriteUInt32LittleEndian(cast.AsSpan(10 + 2), 77);
        units.AmmoRecharge312 = (caster, spell) => caster == Hero && spell == 77 ? 28.8f : 0f;
        TestAssert.Equal(28.8f, BitConverter.ToSingle(Patch312Wire.From150(3, cast, units)!.AsSpan()[^4..]), "the seconds a charge takes");
        cast[^17] = 0x33;
        TestAssert.Equal((byte)0x3B, Patch312Wire.From150(3, cast, units)![^25], "the use slot is the last of a longer spellbook");
        cast[^17] = 42;
        TestAssert.Equal((byte)42, Patch312Wire.From150(3, cast, units)![^25], "the extra slots kept their numbers");
        var request = Blank(0x9A, 26);
        request[5] = 0x80 | 0x3B;
        TestAssert.Equal((byte)(0x80 | 0x33), Patch312Wire.To150(1, request)[5], "a use, from the client");
        units.TrackCharacter312(SpellPackets.PushCharacterData(Hero, 7, "QuinnValor").Plaintext.Span);
        TestAssert.Equal(Patch150Wire.CharacterPackageHash("QuinnValor", 2), U32(Patch312Wire.From150(3, cast, units)!, 29), "the pushed character");
        units.TrackCharacter312(SpellPackets.PopCharacterData(Hero, 7).Plaintext.Span);
        TestAssert.Equal(Patch150Wire.CharacterPackageHash("Quinn", 2), U32(Patch312Wire.From150(3, cast, units)!, 29), "then its own again");
    }

    [Check("protocol.312-layouts")]
    public static void LayoutsMove()
    {
        var units = new Patch150Units { Unit312 = _ => new Patch312Unit(new Position3(1, 2, 3), 200, Hero, 4, "Ezreal", 0) };
        byte[] Wire(byte[] packet) => Patch312Wire.From150(3, packet, units)!;
        foreach (var (opcode, from, to) in new (byte, int, int)[]
                 {
                     (0x23, 33, 45), (0x33, 6, 10), (0x36, 303, 307), (0x47, 21, 17), (0x5B, 16, 23), (0x60, 331, 335), (0x6C, 12, 13),
                     (0x7A, 168, 174), (0x87, 9, 13), (0xCD, 179, 183), (0x51, 4492, 4360),
                 })
            TestAssert.Equal(to, Wire(Blank(opcode, from)).Length, $"0x{opcode:X2}");
        var bubble = Wire(Blank(0x23, 33));
        TestAssert.Equal(2f, BinaryPrimitives.ReadSingleLittleEndian(bubble.AsSpan(0x19)), "the unit's height");
        TestAssert.Equal(0xFFFFFFFEu, U32(bubble, 9), "a unit's sight is its whole team's");
        TestAssert.Equal(0xFFFFFFFEu, U32(Wire(Blank(0x75, 41)), 9), "so is a point's");
        var pet = Wire(Blank(0x36, 303));
        TestAssert.Equal(200u, U32(pet, 0x1E), "the pet's team");
        TestAssert.Equal(Hero, U32(Wire(Blank(0x7A, 168)), 9), "the minion's owner");
        TestAssert.Equal("FE341200400701000300000001000000FFFFFFFF00000C4200000C42",
            Convert.ToHexString(Patch312Wire.ToClient(3, SpellPackets.AmmoUpdate(0x40001234, 3, 1, 35, 35).Plaintext.Span, units)!), "charges, as in a replay");
        TestAssert.Equal("93341200407700780001000000",
            Convert.ToHexString(Patch312Wire.ToClient(3, SpellPackets.SetResourceState(0x40001234, 1).Plaintext.Span, units)!), "the bar's state, as in a replay");
        TestAssert.Equal(15, Patch312Wire.ToClient(3, SpellPackets.ChangeMissileSpeed(Hero, 500, 0.75f).Plaintext.Span, units)!.Length);
        var icon = Patch312Wire.ToClient(3, SpawnPackets.UnitSetMinimapIcon(Hero, "Relic").Plaintext.Span, units)!;
        TestAssert.Equal(139, icon.Length);
        TestAssert.Equal("0152656C696300", Convert.ToHexString(icon.AsSpan(9, 7)), "the icon changes");
        TestAssert.Equal((byte)0, icon[0x4A], "the border does not");
        TestAssert.Equal(142, Wire(Blank(0x19, 39)).Length, "the message is a fixed field");
        var voice = Patch312Wire.ToClient(3, SpellPackets.ChangeCharacterVoice(Hero, "_evo_WR").Plaintext.Span, units)!;
        TestAssert.Equal(14, voice.Length, "as in the replays");
        var recall = Patch312Wire.ToClient(3, CombatPackets.NpcInstantStopAttack(Hero, 0x11, 0x40020001).Plaintext.Span, units)!;
        TestAssert.Equal("33190000400100024011", Convert.ToHexString(recall), "the dropped swing's missile, then the flags");
    }

    // An entry as in the 3.12 replays: [length u32]"ShyvanaDragon"[skin i32 -1][flags u8][stack id u32], after the item count and the shield byte.
    [Check("protocol.312-a-reveal-names-the-pushed-characters")]
    public static void RevealNamesThePushedCharacters()
    {
        var units = new Patch150Units();
        var enter = VisionPackets.EnterVisibility(Hero, "Shyvana", 0, 600f, 600f, new Position2(1000, 1000))[0];
        byte[] Wire(params PlaintextPacket[] pushes) =>
            Patch312Wire.ToClient(enter.Channel, VisionPackets.WithCharacterStack(enter, pushes).Plaintext.Span, units)!;
        var bare = Wire();
        var one = Wire(SpellPackets.PushCharacterData(Hero, 0x0CEE, "ShyvanaDragon"));
        var entry = "0D000000" + Convert.ToHexString(Encoding.ASCII.GetBytes("ShyvanaDragon")) + "FFFFFFFF00EE0C0000";
        var at = Convert.ToHexString(one).IndexOf("01000000" + entry, StringComparison.Ordinal) / 2;
        TestAssert.True(at > 0, "one entry in the replays' layout");
        TestAssert.Equal(bare.Length + entry.Length / 2, one.Length, "the entry and nothing else");
        TestAssert.True(bare.AsSpan(0, at).SequenceEqual(one.AsSpan(0, at)), "what precedes the entries is the same");
        TestAssert.True(bare.AsSpan(at + 4).SequenceEqual(one.AsSpan(at + 4 + entry.Length / 2)), "and what follows them");
        TestAssert.Equal(0u, U32(bare, at), "no entry without a pushed character");
        var two = Wire(SpellPackets.PushCharacterData(Hero, 5, "ShyvanaDragon"), SpellPackets.PushCharacterData(Hero, 6, "LuluSquill"));
        TestAssert.Equal(2u, U32(two, at), "both layers");
    }

    [Check("protocol.312-spell-tooltips-carry-five-values")]
    public static void SpellTooltipsHoldFiveValues()
    {
        var units = new Patch150Units();
        byte[] Wire(params SpellTooltipEntry[] entries) => Patch312Wire.ToClient(3, SpellPackets.SpellTooltipVariables(entries, Hero).Plaintext.Span, units)!;
        float Value(byte[] packet, int row, int index) => BinaryPrimitives.ReadSingleLittleEndian(packet.AsSpan(7 + 25 * row + 5 + 4 * index));
        foreach (var packet in new[] { Wire(new(0, 1, 2, 3), new(1, 4, 5, 6)), Wire(new(0, 1, 2, 3), new(1, 4, 5, 6, 7, 8)) })
        {
            TestAssert.Equal(57, packet.Length, "two rows of 25 bytes");
            TestAssert.Equal(Hero, U32(packet, 32), "the second row's unit");
            TestAssert.Equal(61, packet[36], "and its slot");
            for (var index = 0; index < 3; index++) TestAssert.Equal(4f + index, Value(packet, 1, index));
            TestAssert.Equal(0f, Value(packet, 0, 3), "the first spell has no fourth value");
        }
        var five = Wire(new(0, 1, 2, 3), new(1, 4, 5, 6, 7, 8));
        TestAssert.Equal(7f, Value(five, 1, 3), "@f4@");
        TestAssert.Equal(8f, Value(five, 1, 4), "@f5@");
    }

    /// <summary>The Dragon's and Baron Nashor's deaths as the replays have them: the killer, the monster, and the hash of its name in 82 bytes.</summary>
    [Check("protocol.312-dragon-and-baron-deaths-are-announced")]
    public static void EpicMonsterDeaths()
    {
        const uint monster = 0x4002029F;
        var hero = new Entity(Hero, EntityKind.Hero, UnitType.Hero, Team.Order, new Position2(0.0, 0.0));
        Entity Neutral(string name) => new(monster, EntityKind.Neutral, UnitType.Monster, Team.Neutral, new Position2(0.0, 0.0)) { Name = name };
        foreach (var (name, id, hash) in new[] { ("Dragon", 0x8B, "13BCD4BC"), ("Worm", 0x8D, "33DEC5D7") })
        {
            var wire = Patch312Wire.ToClient(3, RiftAnnouncements.UnitDied(Neutral(name), hero)!.Plaintext.Span, new Patch150Units())!;
            TestAssert.Equal($"4400000000{id:X2}190000409F020240" + new string('0', 112) + hash + "0000000000000000", Convert.ToHexString(wire), name);
        }
        TestAssert.True(RiftAnnouncements.UnitDied(Neutral("Golem"), hero) is null, "another monster");
        TestAssert.True(RiftAnnouncements.UnitDied(Neutral("Dragon"), null) is null, "no champion credited");
    }

    /// <summary>The opening tips of maps 8 and 12 as the six 3.11 replays have them: the player's hero, the text, the title, the command, the id.</summary>
    [Check("protocol.312-opening-tips")]
    public static void OpeningTipPackets()
    {
        var steps = OpeningTips.For(GameMaps.CrystalScar);
        TestAssert.Equal("15.7+1,30.2+2,45.7+3,80.9-1,80.9-2,80.9-3", string.Join(',', steps.Select(step =>
            FormattableString.Invariant($"{step.HudTime}{(step.Shows ? '+' : '-')}{step.TipId}"))));
        TestAssert.Equal("game_aram_tip_text_buying,game_aram_tip_text_noheal", string.Join(',',
            OpeningTips.For(GameMaps.HowlingAbyss).Where(step => step.Shows).Select(step => step.Text)));
        TestAssert.Equal(0, OpeningTips.For(1).Count, "no tip on Summoner's Rift");
        var wire = Patch312Wire.ToClient(3, TutorialPackets.Tip(0x40000005, TutorialPackets.ShowTip, 1, steps[0].Text, steps[0].Title).Plaintext.Span)!;
        TestAssert.Equal(394, wire.Length);
        TestAssert.Equal("5405000040", Convert.ToHexString(wire.AsSpan(0, 5)));
        TestAssert.Equal("game_odin_tip_text_capture", Encoding.ASCII.GetString(wire, 5, 128).TrimEnd('\0'));
        TestAssert.Equal("game_odin_tip_title_capture", Encoding.ASCII.GetString(wire, 0x85, 128).TrimEnd('\0'));
        TestAssert.Equal("0001000000", Convert.ToHexString(wire.AsSpan(0x185)));
    }

    [Check("protocol.312-chat-and-clock")]
    public static void ChatAndClock()
    {
        var chat = Patch312Wire.ToClient(ChatPackets.Channel, ChatPackets.Envelope(5, true, "ok"u8).Plaintext.Span)!;
        TestAssert.Equal(57, chat.Length);
        TestAssert.Equal((byte)0x68, chat[0]);
        TestAssert.Equal(1u, U32(chat, 0x0A), "team chat");
        TestAssert.True(Patch312Wire.FromClient(ChatPackets.Channel, chat).AsSpan().SequenceEqual(ChatPackets.Envelope(5, true, "ok"u8).Plaintext.Span),
            "the same envelope back");
        var clock = Patch312Wire.FromClient(2, Blank(0x08, 13));
        TestAssert.Equal(49, clock.Length);
        TestAssert.True(clock.AsSpan(9, 8).SequenceEqual(Blank(0x08, 13).AsSpan(5)), "the server time and the client time");
        TestAssert.Equal(Patch312Wire.GameOptionsOpcode, Patch312Wire.FromClient(1, Blank(0x46, 6))[0], "the options, a packet only 3.12 has");
        TestAssert.Equal("FD010000400A01", Convert.ToHexString(Patch312Wire.FromClient(1, Convert.FromHexString("FE010000400A01"))), "the shop's undo");
        TestAssert.Equal("FE010000400B0103", Convert.ToHexString(Patch312Wire.ToClient(3, ItemsPackets.SetUndoEnabled(0x40000001, 3).Plaintext.Span)!), "its count");
    }

    /// <summary>The scripts' bar colours go out as SetPARState, 13 bytes; Tryndamere's are not sent (3.11 and 3.12 replays).</summary>
    [Check("protocol.312-bar-colours-are-a-state")]
    public static void BarColoursAreAState()
    {
        static byte[]? State(Entity unit, ParColorOverride? value) =>
            SpellPackets.ResourceStateOf(unit, value) is { } packet ? Patch312Wire.ToClient(packet.Channel, packet.Plaintext.Span, new Patch150Units()) : null;
        var red = new ParColorOverride(0xFFFF0000u, 0xFFFF0000u);
        var rumble = new Entity { NetId = Hero, ChampionName = "Rumble" };
        TestAssert.Equal(0u, U32(State(rumble, new ParColorOverride(0xFFFFFFFFu, 0xFFFFFFFFu))!, 9), "his white bar is the plain state");
        foreach (var expected in new byte[] { 0, 1, 2 })
        {
            if (expected == 2) rumble.Buffs.Add(new BuffState("RumbleOverheat"));
            var wire = State(rumble, expected == 0 ? null : red)!;
            TestAssert.Equal(13, wire.Length);
            TestAssert.Equal((byte)0x93, wire[0]);
            TestAssert.Equal(Hero, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(1)));
            TestAssert.Equal((uint)expected, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(9)));
        }
        TestAssert.True(State(new Entity { NetId = Hero, ChampionName = "Tryndamere" }, red) is null);
    }

    /// <summary>One packet of every builder goes through the conversion: none throws, and only the listed ones have no 3.12 form.</summary>
    [Check("protocol.312-every-builder-converts")]
    public static void EveryBuilderConverts()
    {
        var units = new Patch150Units { Unit312 = _ => new Patch312Unit(new Position3(1, 2, 3), 100, Hero, 4, "Ezreal", 0) };
        var dropped = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var probe in PacketCatalogChecks.Probes())
        {
            var plain = probe.Packet.Plaintext.Span;
            var wire = Patch312Wire.ToClient(probe.Packet.Channel, plain, units);
            if (wire is null) dropped.Add(probe.Builder);
        }
        TestAssert.Equal("CombatPackets.OnEventWorld CombatPackets.UnitApplyHeal " +
            "DominionPackets.CreateRespawnPoint DominionPackets.SetRespawnPointState SpellPackets.ChangeParColorOverride",
            string.Join(" ", dropped), "the probes with no 3.12 packet (the world event is the probe's: its number has no 1.0.0.150 name)");
    }

    /// <summary>
    /// NOT RETAIL (RosterLimits): up to five a side the SynchVersion is the client's own; with a larger side, the places 13 to 16 follow it and a flag
    /// says so, for the changed copy of the game (GameTeamSize).
    /// </summary>
    [Check("protocol.312-synch-version-of-large-teams")]
    public static void SynchVersionOfLargeTeams()
    {
        const int entries = 0x0A, entry = 181;
        foreach (var (order, chaos, extra) in new[] { (5, 5, 0), (1, 5, 0), (6, 6, 4), (1, 6, 4), (8, 8, 4) })
        {
            var what = $"{order} against {chaos}";
            var players = Enumerable.Range(0, order + chaos)
                .Select(index => new LeagueLoadingPlayer((ulong)(1000 + index), $"Player{index:00}", "Annie", index < order ? 100 : 200)).ToArray();
            var packet = LoadingPackets.SynchVersionS2C(players: players);
            TestAssert.Equal(LoadingPackets.SynchVersionLength + extra * LoadingPackets.PlayerLiteInfoLength, packet.Plaintext.Length, what);
            var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.Span)!;
            TestAssert.Equal(Patch312Wire.SynchVersionLength + extra * entry, wire.Length, what);
            TestAssert.Equal(extra > 0, (wire[5] & Patch312Wire.MorePlayers) != 0, what + ": the flag");
            for (var index = 0; index < 12 + extra; index++)
            {
                var at = index < 12 ? entries + index * entry : Patch312Wire.SynchVersionLength + (index - 12) * entry;
                var id = BinaryPrimitives.ReadUInt64LittleEndian(wire.AsSpan(at));
                TestAssert.Equal(index < players.Length ? players[index].PlayerId : ulong.MaxValue, id, $"{what}: place {index}");
                if (index < players.Length)
                    TestAssert.True(Encoding.ASCII.GetString(wire, at, entry).Contains(players[index].Name, StringComparison.Ordinal), $"{what}: the name of place {index}");
            }
        }
        TestAssert.Throws<ArgumentOutOfRangeException>(() => LoadingPackets.SynchVersionS2C(players:
            Enumerable.Range(0, 17).Select(index => new LeagueLoadingPlayer((ulong)(1000 + index), "Name", "Annie", 100)).ToArray()));
    }

    /// <summary>The music cue packet goes out as S2C_InteractiveMusicCommand, byte for byte the Prepare of cue 15 of the 3.11 replays.</summary>
    [Check("protocol.312-music-cue-is-the-interactive-music-command")]
    public static void MusicCueIsTheInteractiveMusicCommand()
    {
        var packet = CombatPackets.MusicCueCommand(Hero, MusicCueAction.Begin, 15);
        var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.Span, new Patch150Units())!;
        TestAssert.Equal(14, wire.Length);
        TestAssert.Equal((byte)0xDC, wire[0]);
        TestAssert.Equal(Hero, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(1)));
        TestAssert.Equal((byte)1, wire[5]);
        TestAssert.Equal(15u, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(6)));
        TestAssert.Equal(0u, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(10)));
    }

    /// <summary>
    /// The units a slot aims from besides its owner (Zed's shadows): a count, then the ids; in the 3.12 replays 331 with none, 387 with one, 18 with two.
    /// Bit 0x10 of PlayAnimation is a script's own parameter.
    /// </summary>
    [Check("protocol.312-offset-units-are-counted")]
    public static void OffsetUnits()
    {
        var units = new Patch150Units { Unit312 = _ => null };
        foreach (var ids in new uint[][] { [], [0x40000101], [0x40000101, 0x40000102] })
        {
            var packet = SpellPackets.SpellOffsetTargets312(Hero, 0, ids);
            var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.Span, units)!;
            TestAssert.Equal((byte)6, wire[6], "the type");
            TestAssert.Equal((byte)ids.Length, wire[7], "the count");
            TestAssert.Equal(8 + 4 * ids.Length, wire.Length);
            for (var i = 0; i < ids.Length; i++) TestAssert.Equal(ids[i], BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(8 + 4 * i)));
        }
    }
}
