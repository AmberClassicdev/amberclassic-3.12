using Amberline.Network.Protocol;
using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>How long effects and buffs last in the 3.11 and 3.12 replays, and which shared buffs the client is told of.</summary>
public static class Replay312Checks
{
    private static Match Arena(string champion, double gap, int rank = 5)
    {
        var match = new Match(champion, foeChampion: "Sivir");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7000 + gap, 7000);
        match.Foe.MaxHealth = match.Foe.Health = 20000;
        match.Learn(rank);
        match.Refill();
        match.Advance(0.3);
        return match;
    }

    // When the effect was created and when it was removed (null: never), as one client saw it.
    private static (double From, double? To) Life(WireCapture capture, string effect)
    {
        var create = capture.Packets.FirstOrDefault(entry => EffectNamed(entry.Packet, effect));
        TestAssert.True(create.Packet is not null, $"{effect} is created");
        var id = BinaryPrimitives.ReadUInt32LittleEndian(create.Packet!.Plaintext.Span[25..]);
        var kill = capture.Packets.FirstOrDefault(entry => entry.Packet.Plaintext.Span[0] == 0x3D &&
            BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[5..]) == id);
        return (create.At, kill.Packet is null ? null : kill.At);
    }

    private static void Lasts(string champion, int slot, string effect, double least, double most, double gap = 250, double wait = 12)
    {
        using var match = Arena(champion, gap);
        var capture = Observe(match, match.Hero.Team, match.Hero);
        TestAssert.True(match.Cast(slot, match.Foe) || match.Cast(slot, match.Hero), $"{champion} casts");
        match.Advance(wait);
        var (from, to) = Life(capture, effect);
        TestAssert.True(to is not null, $"{effect} is removed");
        TestAssert.True(to - from >= least && to - from <= most, $"{effect} lasts {to - from:0.00} s, {least} to {most} expected");
    }

    [Check("scripting.replay-312-looping-effects-leave-with-their-spell")]
    public static void EffectsLeave()
    {
        Lasts("Amumu", 3, "cursebandages_cas1", 1.7, 2.35);
        Lasts("Nasus", 0, "nassus_siphonstrike_beam_buf", 9.8, 10.4);
        Lasts("Trundle", 1, "trundle_w_ground", 7.9, 8.3);
        Lasts("Rengar", 3, "RengarR_cast", 0.9, 1.4);
        Lasts("Twitch", 0, "twitch_invis_cas", 1.2, 1.6);
        Lasts("Ziggs", 3, "ZiggsR_flames_green_team", 2.0, 2.5);
    }

    [Check("scripting.replay-312-control-lasts-as-long-as-in-the-replays")]
    public static void ControlLasts()
    {
        double Longest(string champion, int slot, string buff, int rank)
        {
            using var match = Arena(champion, 250, rank);
            TestAssert.True(match.Cast(slot, match.Foe), $"{champion} casts");
            for (var wait = 0.0; wait < 2 && Buff(match.Foe, buff) is null; wait += Step) match.Advance(Step);
            var start = match.Now;
            while (Buff(match.Foe, buff) is not null && match.Now - start < 5) match.Advance(Step);
            return match.Now - start;
        }
        // The buff leaves at the next quarter-second pass of its holder.
        for (var rank = 1; rank <= 5; rank++)
        {
            var lasted = Longest("Lulu", 1, "LuluWTwo", rank);
            var expected = 1 + 0.25 * rank;
            TestAssert.True(lasted >= expected - 0.04 && lasted <= expected + 0.3, $"Whimsy at rank {rank}: {lasted:0.00} s for {expected}");
        }
        var suppressed = Longest("Warwick", 3, "Suppression", 3);
        TestAssert.True(suppressed is > 1.7 and < 2.2, $"Infinite Duress holds {suppressed:0.00} s");
    }

    // The armor debuff of both dashes is a BUFF_Shred.
    [Check("scripting.replay-312-slice-and-dice-shreds-armor")]
    public static void SliceShred()
    {
        using var match = Arena("Renekton", 250);
        TestAssert.True(match.Cast(2, at: new Position2(7450, 7000)), "Slice is cast");
        match.Advance(0.8);
        match.Hero.Mana = match.Hero.MaxMana;
        match.Foe.Position = new Position2(match.Hero.Position.X - 250, 7000);
        TestAssert.True(match.Cast(2, at: new Position2(match.Hero.Position.X - 450, 7000)), "Dice is cast");
        match.Advance(0.8);
        TestAssert.Equal(BuffType.Shred, Buff(match.Foe, "RenektonSliceAndDiceDebuff")!.Type, "the debuff's type");
    }

    // 3.12.0.258 keeps the scripts and particles that several champions share in DATA/Shared; read in DATA/Spells alone, they were taken for unknown to the client.
    [Check("scripting.replay-312-shared-buffs-reach-the-client")]
    public static void SharedBuffs()
    {
        foreach (var name in new[] { "Stun", "Slow", "Suppression", "Root", "Stealth", "Haste", "MoveAway", "Blind" })
            TestAssert.True(GameData.Default.ClientKnowsBuff(name), $"the client knows {name}");
        foreach (var name in new[] { "globalhit_physical.troy", "BloodSlash.troy", "Global_Slow.troy" })
            TestAssert.True(GameData.Default.HasClientParticle(name), $"the client has {name}");
        foreach (var (champion, slot, buff) in new[] { ("Amumu", 0, "Stun"), ("Warwick", 3, "Suppression"), ("XinZhao", 2, "Slow") })
        {
            using var match = Arena(champion, 250);
            var capture = Observe(match, match.Hero.Team, match.Hero);
            TestAssert.True(match.Cast(slot, match.Foe), $"{champion} casts");
            match.Advance(1.5);
            var hash = Amberline.Network.Protocol.SpellPackets.BuffNameHash(buff);
            TestAssert.True(capture.Packets.Any(entry => entry.Packet.Plaintext.Span[0] == Amberline.Network.Protocol.SpellPackets.BuffAddOpcode &&
                BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[1..]) == match.Foe.NetId &&
                BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[9..]) == hash), $"{champion}: {buff} is announced");
        }
    }

    [Check("scripting.replay-312-flagged-casts-do-not-count-for-sheen")]
    public static void FlaggedCasts()
    {
        foreach (var (champion, slot, counts) in new[] { ("Nidalee", 3, false), ("Anivia", 3, false), ("Anivia", 2, true) })
        {
            using var match = Arena(champion, 250);
            match.Hero.Inventory = [new InventorySlot(3057), null, null, null, null, null];
            match.Advance(0.3);
            match.Hero.Mana = match.Hero.MaxMana;
            TestAssert.True(match.Cast(slot, match.Foe) || match.Cast(slot, match.Hero) || match.Cast(slot, at: match.Foe.Position), $"{champion} casts");
            match.Advance(0.4);
            TestAssert.Equal(counts, Buff(match.Hero, "Sheen") is not null, $"{champion} {slot}: Sheen");
        }
    }

    // The clips the 3.12 server plays with a cast: name, seconds, locked, blended.
    [Check("scripting.replay-312-casts-play-their-clip")]
    public static void Clips()
    {
        foreach (var (champion, slot, clip, seconds, locked, blended) in new (string, int, string, float, bool, bool)[]
        {
            ("Katarina", 3, "Spell4", 0, true, false), ("Katarina", 1, "spell2", 0.5f, false, true), ("Zyra", 1, "Spell2", 0, false, true),
            ("Heimerdinger", 3, "Spell3", 3, false, true), ("Jax", 2, "Spell3", 2.25f, false, false), ("Nocturne", 1, "Spell2", 0, false, true),
            ("Nocturne", 3, "Spell4b", 1, false, false), ("MasterYi", 3, "Spell4", 0, false, true), ("Varus", 0, "Spell1", 0, false, true),
            ("Sejuani", 0, "Spell1", 0, false, true),
        })
        {
            using var match = Arena(champion, 250);
            var capture = Observe(match, match.Hero.Team, match.Hero);
            match.Advance(2);
            match.Refill();
            TestAssert.True(match.Cast(slot, match.Foe) || match.Cast(slot, match.Hero) || match.Cast(slot, at: match.Foe.Position), $"{champion} casts");
            match.Advance(0.4);
            var expected = Amberline.Network.Protocol.SpellPackets.PlayAnimation(match.Hero.NetId, clip, false, locked, blended, seconds, 0).Plaintext;
            TestAssert.True(capture.Packets.Any(entry => entry.Packet.Plaintext.Span.SequenceEqual(expected.Span)), $"{champion} plays {clip}");
            if (champion != "Katarina" || slot != 3) continue;
            TestAssert.True(match.Hero.AnimationLocked, "the clip is locked during the channel");
            match.Advance(3);
            TestAssert.False(match.Hero.AnimationLocked, "and let go as it ends");
        }
    }

    // The holds of these casts are internal buffs in 3.12 (no Root on the caster in 392 casts); the readiness of Umbra Blades too (67 empowered attacks).
    [Check("scripting.replay-312-internal-buffs-stay-on-the-server")]
    public static void InternalBuffs()
    {
        foreach (var (champion, slot, buff) in new[] { ("Darius", 2, "Root"), ("Zyra", 2, "Root"), ("Nocturne", 2, "NocturneUmbraBlades") })
        {
            using var match = Arena(champion, 250);
            var capture = Observe(match, match.Hero.Team, match.Hero);
            if (champion == "Nocturne") match.Advance(11);
            else
            {
                TestAssert.True(match.Cast(slot, at: match.Foe.Position), $"{champion} casts");
                match.Advance(Step);
            }
            TestAssert.True(Buff(match.Hero, buff) is not null, $"{champion} has {buff}");
            match.Advance(0.5);
            var hash = Amberline.Network.Protocol.SpellPackets.BuffNameHash(buff);
            TestAssert.False(capture.Packets.Any(entry => entry.Packet.Plaintext.Span[0] == Amberline.Network.Protocol.SpellPackets.BuffAddOpcode &&
                BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[1..]) == match.Hero.NetId &&
                BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[9..]) == hash), $"{champion}: {buff} is not announced");
        }
    }

    // The pool slows for 0.3 s at a time, so the slow ends with it or as the unit leaves.
    [Check("scripting.replay-312-sanguine-pool-slow-ends-as-the-unit-leaves")]
    public static void PoolSlow()
    {
        using var match = Arena("Vladimir", 250);
        TestAssert.True(match.Cast(1, match.Hero), "Sanguine Pool is cast");
        match.Advance(0.6);
        TestAssert.True(Buff(match.Foe, "VladimirSanguinePoolSlow") is not null && Buff(match.Foe, "Slow") is null, "the pool's own slow");
        var slowed = match.Foe.Speed;
        match.Foe.Position = new Position2(9000, 7000);
        match.Advance(0.6);
        TestAssert.True(Buff(match.Foe, "VladimirSanguinePoolSlow") is null, "gone 0.6 s after leaving");
        match.Advance(0.3); // His speed is his own again on his next update.
        TestAssert.True(slowed < 0.75 * match.Foe.Speed, $"it slowed by 40 %: {slowed:0} against {match.Foe.Speed:0}");
    }

    // Flag 0x80 is FacesTarget whether the effect has a target or not, 0x10 a direction.
    [Check("scripting.replay-312-facing-flags-of-effects")]
    public static void FacingFlags()
    {
        foreach (var (champion, slot, effect, flags) in new (string, int, string, ushort)[]
        {
            ("Riven", 0, "exile_Q_01_detonate", 0xB0), ("Zyra", 2, "Zyra_E_sequence_impact", 0xB0), ("Jinx", 1, "Jinx_W_Beam", 0x30),
            ("Volibear", 2, "volibear_E_aoe_indicator", 0x20), ("Katarina", 3, "katarina_deathLotus_tar", 0x20), ("Nautilus", 0, "nautilus_q_impact_enemy_sound", 0x1A0),
        })
        {
            using var match = Arena(champion, 250);
            var capture = Observe(match, match.Hero.Team, match.Hero);
            TestAssert.True(match.Cast(slot, at: match.Foe.Position) || match.Cast(slot, match.Foe) || match.Cast(slot, match.Hero), $"{champion} casts");
            match.Advance(1.5);
            var create = capture.Packets.FirstOrDefault(entry => EffectNamed(entry.Packet, effect));
            TestAssert.True(create.Packet is not null, $"{effect} is created");
            TestAssert.Equal(flags, BinaryPrimitives.ReadUInt16LittleEndian(create.Packet!.Plaintext.Span[10..]), $"{effect}: flags");
        }
    }

    // Effects Riot's server named wrongly in 3.12: the client gets the same hash and draws nothing.
    [Check("scripting.replay-312-misnamed-effects-keep-riots-hash")]
    public static void MisnamedEffects()
    {
        foreach (var (champion, hash, drawn) in new[]
                 { ("Viktor", 0x0930D1D9u, "Viktor_ChaosStorm_indicator02"), ("Fizz", 0x00120FE0u, "Fizz_SharkSplash_Ground"), ("Lulu", 0x09C2C189u, "LuluSignalNovaReverse") })
        {
            using var match = Arena(champion, 400);
            var capture = Observe(match, match.Hero.Team, match.Hero);
            TestAssert.True(match.Cast(3, at: match.Foe.Position) || match.Cast(3, match.Foe) || match.Cast(3, match.Hero), $"{champion} casts");
            match.Advance(4);
            var names = capture.Packets.Where(entry => entry.Packet.Plaintext.Span[0] == FxPackets.CreateGroupOpcode)
                .Select(entry => BinaryPrimitives.ReadUInt32LittleEndian(entry.Packet.Plaintext.Span[6..])).ToList();
            TestAssert.True(names.Contains(hash), $"{champion}: 0x{hash:X8} is sent");
            TestAssert.False(names.Contains(SpellPackets.BuffNameHash(drawn)), $"{champion}: {drawn} is not");
            TestAssert.False(match.Runtime.GameData.Paths.ParticleNameHashes150().ContainsKey(hash), $"{champion}: the conversion for the client leaves 0x{hash:X8} as it is");
        }
    }

    // Nidalee in brush: Riot renewed Prowl on every pass of her script, 0.26 s apart (2 969 renewals); ours sent one a second.
    [Check("scripting.replay-312-prowl-is-renewed-on-every-pass")]
    public static void ProwlRenewals()
    {
        using var match = new Match("Nidalee");
        var grid = match.Runtime.Navigation;
        match.Hero.Position = Enumerable.Range(0, grid.CountX * grid.CountY).Select(index => grid.CellToWorld(new NavCell(index % grid.CountX, index / grid.CountX)))
            .First(point => grid.IsMovementWalkable(point) && grid.BrushIdAt(point) is not null);
        match.Advance(0.6);
        var prowl = Buff(match.Hero, "Prowl");
        TestAssert.True(prowl is not null, "she prowls");
        var capture = Observe(match, match.Hero.Team, match.Hero);
        match.Advance(3.0);
        var renewals = capture.Packets.Count(entry => entry.Packet.Plaintext.Span is var bytes && bytes.Length > 6 && bytes[0] == SpellPackets.BuffUpdateCountOpcode &&
            BinaryPrimitives.ReadUInt32LittleEndian(bytes[1..]) == match.Hero.NetId && bytes[5] == prowl!.Slot);
        TestAssert.True(renewals is >= 10 and <= 13, $"{renewals} renewals in three seconds");
    }

    // The cast answer of a cone names the caster's own place as its end point (5 172 casts of seventeen cones, none otherwise).
    [Check("scripting.replay-312-a-cone-ends-at-its-caster")]
    public static void ConeEnd()
    {
        using var match = Arena("Annie", 300);
        var capture = Observe(match, match.Hero.Team, match.Hero);
        TestAssert.True(match.Cast(1, at: match.Foe.Position), "Incinerate");
        match.Advance(0.5);
        var answer = capture.Packets.Select(entry => entry.Packet.Plaintext).First(packet => packet.Span[0] == SpellPackets.CastSpellAnswerOpcode &&
            BinaryPrimitives.ReadUInt32LittleEndian(packet.Span[1..]) == match.Hero.NetId).ToArray();
        // The cast record starts at byte 9 (length, spell, spell net id, rank, attack speed, caster, missile, then the two points).
        TestAssert.Near(match.Foe.Position.X, BinaryPrimitives.ReadSingleLittleEndian(answer.AsSpan(9 + 0x17)), 1.0, "the aim");
        TestAssert.Near(match.Hero.Position.X, BinaryPrimitives.ReadSingleLittleEndian(answer.AsSpan(9 + 0x23)), 1.0, "the end");
    }
}
