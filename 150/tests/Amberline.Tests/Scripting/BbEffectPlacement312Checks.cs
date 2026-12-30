using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Simulation.Spells;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Where the server draws the projectiles and effects of the spells: the heights, aims and anchors of the 3.11 and 3.12 replays. The points are on Summoner's
/// Rift; heights are above the navigation ground.
/// </summary>
public static class BbEffectPlacement312Checks
{
    private static float Single(PlaintextPacket packet, int offset) => BinaryPrimitives.ReadSingleLittleEndian(packet.Plaintext.Span[offset..]);

    /// <summary>The first 0x41 (or, with <paramref name="answer"/>, 0xBD cast answer) of <paramref name="missile"/> after the hero cast <paramref name="slot"/> at <paramref name="reach"/> ahead of <paramref name="from"/>, (7000, 7000) by default.</summary>
    private static (PlaintextPacket Packet, Func<double, double, double> Ground) Fired(string champion, int slot, string missile, double reach, bool answer = false, Position2? from = null)
    {
        using var match = new Match(champion, foeChampion: "Annie");
        match.Learn(1);
        var start = from ?? new Position2(7000, 7000);
        match.Hero.Position = start;
        match.Foe.Position = new Position2(12000, 11000);
        match.Advance(0.3);
        match.Refill();
        var wire = Observe(match, Team.Order, match.Hero);
        TestAssert.True(match.Cast(slot, at: new Position2(start.X + reach, start.Z)), $"{champion} casts slot {slot}");
        match.Advance(1.6);
        var spell = SpellSystem.ProtocolHash(missile);
        var packet = wire.Packets.Select(item => item.Packet).FirstOrDefault(packet => packet.Plaintext.Length > 60 && (packet.Plaintext.Span[0] == 0x41 || answer && packet.Plaintext.Span[0] == SpellPackets.CastSpellAnswerOpcode) && MissileOf(packet)?.Spell == spell)
            ?? throw new InvalidOperationException($"{missile} is not fired");
        var navigation = match.Runtime.Spells.Movement.Navigation;
        return (packet, (x, z) => navigation.HeightAt(new Position2(x, z)));
    }

    /// <summary>
    /// A line missile leaves at its launch height and ends at the height of the point it was given plus its LineMissileTargetHeightAugment. The client keeps
    /// the height of the start along the whole flight, so a wrong one shows for all of it.
    /// </summary>
    [Check("scripting.312-line-missiles-leave-and-end-at-the-replays-heights")]
    public static void LineMissileHeights()
    {
        foreach (var (champion, slot, missile, start, end) in new[]
                 {
                     ("Ezreal", 0, "EzrealMysticShotMissile", 100.0, 100.0), ("Lux", 0, "LuxLightBindingMis", 100.0, 100.0), ("Lulu", 0, "LuluQMissile", 100.0, 100.0),
                     ("Thresh", 0, "ThreshQMissile", 100.0, 100.0), ("Lucian", 3, "LucianRMissile", 400.0, 150.0), ("Khazix", 1, "KhazixWMissile", 100.0, 100.0),
                     ("Aatrox", 2, "AatroxEConeMissile", 0.0, 0.0),
                 })
        {
            var (packet, ground) = Fired(champion, slot, missile, 500);
            TestAssert.Near(ground(Single(packet, 53), Single(packet, 61)) + start, Single(packet, 57), 12.0, $"the start of {missile}");
            TestAssert.Near(ground(Single(packet, 65), Single(packet, 73)) + end, Single(packet, 69), 12.0, $"the end of {missile}");
        }
    }

    /// <summary>
    /// The point the cast names: the point of the click, held to the reach of the spell (Super Mega Death Rocket 1050 ahead past about 1100, Blinding Assault 800,
    /// Void Spikes 850). The spells of targeting type 7 name the point at full range first and the click second.
    /// </summary>
    [Check("scripting.312-line-missiles-aim-at-the-click")]
    public static void LineMissileAims()
    {
        foreach (var (champion, slot, missile, reach, aim) in new[]
                 {
                     ("Jinx", 3, "JinxR", 700.0, 700.0), ("Jinx", 3, "JinxR", 3000.0, 1050.0), ("Quinn", 0, "QuinnQMissile", 500.0, 500.0), ("Quinn", 0, "QuinnQMissile", 1000.0, 800.0),
                     ("Khazix", 1, "KhazixWMissile", 500.0, 500.0), ("Khazix", 1, "KhazixWMissile", 1000.0, 850.0),
                 })
        {
            var (packet, _) = Fired(champion, slot, missile, reach, answer: true);
            TestAssert.Near(7000 + aim, Single(packet, packet.Plaintext.Span[0] == 0x41 ? 133 : 44), 12.0, $"{missile} cast {reach} ahead");
        }
    }

    /// <summary>
    /// The client names a cast's point without its height; a cone's cast answer names it at the caster's own height, not the ground's under the point (719 of the
    /// 735 cone casts of the replays that tell the two apart). Cast from the river to its bank, 122 higher.
    /// </summary>
    [Check("scripting.312-cones-aim-at-the-casters-height")]
    public static void ConeAims()
    {
        foreach (var (champion, slot, spell) in new[] { ("Annie", 1, "Incinerate"), ("Darius", 2, "DariusAxeGrabCone"), ("Talon", 1, "TalonRake") })
        {
            var (packet, ground) = Fired(champion, slot, spell, 400, answer: true, from: new Position2(6000, 8700));
            TestAssert.True(ground(6400, 8700) - ground(6000, 8700) > 100, "the bank is higher than the river");
            TestAssert.Near(ground(6000, 8700), Single(packet, 48), 12.0, $"the height of {spell}'s point");
        }
    }

    /// <summary>Petrifying Gaze shows her glow and its own burst when the cast ends (31 of 32 casts in the 3.11 replays); the 3.12 record names the slot's spell CassiopeiaPetrifyingGazeSpell.</summary>
    [Check("scripting.312-petrifying-gaze-shows-its-burst")]
    public static void PetrifyingGazeBurst()
    {
        using var match = new Match("Cassiopeia", foeChampion: "Annie");
        match.Learn(1);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(12000, 11000);
        match.Advance(0.3);
        match.Refill();
        var wire = Observe(match, Team.Order, match.Hero);
        TestAssert.True(match.Cast(3, at: new Position2(7400, 7000)), "Cassiopeia casts Petrifying Gaze");
        match.Advance(1.6);
        foreach (var effect in new[] { "cass_skn4_petrify_cas.troy", "cass_skn4_castglow.troy" })
        {
            var hash = BitConverter.GetBytes(SpellPackets.BuffNameHash(effect[..^5]));
            TestAssert.Equal(1, wire.Packets.Count(item => item.Packet.Plaintext.Span.IndexOf(hash) >= 0), $"{effect} is shown once");
        }
    }

    /// <summary>teleportarrive stands at the height of the team's spawn object (3.11 and 3.12 replays: 1 856 on map 1, 91 on map 8).</summary>
    [Check("scripting.312-spawn-object-heights")]
    public static void SpawnObjectHeights()
    {
        foreach (var (map, order, chaos) in new[] { (GameMaps.Normal, 211.9, 195.2), (GameMaps.CrystalScar, -268.3, -234.8) })
        {
            var layout = MapLayout.For(GameDataPaths.Default.ForMap(map));
            TestAssert.Near(order, layout.TeamSpawnHeight(Team.Order), 0.1, $"map {map}, order");
            TestAssert.Near(chaos, layout.TeamSpawnHeight(Team.Chaos), 0.1, $"map {map}, chaos");
        }
    }
}
