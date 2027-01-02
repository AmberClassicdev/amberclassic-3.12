using System.Buffers.Binary;
using System.Text;
using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Replication;
using Amberline.Network.Sessions;
using Amberline.Simulation;
using Amberline.Simulation.Maps;
using Amberline.Simulation.Movement;

namespace Amberline.Tests.Core;

/// <summary>3.12: the Howling Abyss' relic, turrets and scenery, against what Riot's 3.11 ARAM replays show.</summary>
public static class Map12AbyssChecks
{
    private sealed class Silent : IReplicationTransport
    {
        public void Send(PlaintextPacket packet) { }
    }

    /// <summary>The positions Riot's packets carry in three 3.11 replays, to a tenth of a unit.</summary>
    [Check("map12.objects-stand-where-riot-put-them")]
    public static void ObjectsStandWhereRiotPutThem()
    {
        var layout = MapLayout.For(GameDataPaths.Default.ForMap(GameMaps.HowlingAbyss));
        void At(double x, double z, Position2 point, string name)
        {
            TestAssert.Near(x, point.X, 0.1, name + " x");
            TestAssert.Near(z, point.Z, 0.1, name + " z");
        }
        At(1880.3, 1976.9, layout.Nexuses[0].Position, "Order nexus");
        At(10935.8, 10719.6, layout.Nexuses[1].Position, "Chaos nexus");
        At(3110.3, 3189.1, layout.Inhibitors[0].Position, "Order inhibitor");
        At(9690.0, 9524.4, layout.Inhibitors[1].Position, "Chaos inhibitor");
        foreach (var (name, x, z) in new (string, double, double)[]
        {
            ("Turret_T1_C_07", 3809.1, 3829.1), ("Turret_T1_C_08", 4943.5, 4929.8), ("Turret_T1_C_09", 2493.2, 2101.2), ("Turret_T1_C_010", 2052.2, 2561.6),
            ("Turret_T2_L_01", 7883.5, 7768.1), ("Turret_T2_L_02", 9017.6, 8871.4), ("Turret_T2_L_03", 10785.2, 10117.6), ("Turret_T2_L_04", 10354.1, 10574.9),
        })
            // The tutorial, which this map plays without a mode, has three of the eight.
            if (layout.Turrets.SingleOrDefault(turret => turret.Name == name) is { } turret) At(x, z, turret.Position, name);
        var lane = layout.LanePaths["C"];
        At(1976.6, 2371.5, lane[0], "Order barracks marker");
        At(10644.1, 10499.1, lane[^1], "Chaos barracks marker");
        At(2903.6, 3411.3, lane[2], "the first point past the Order inhibitor");
        At(9460.9, 9721.8, lane[^3], "the first point past the Chaos inhibitor");
    }

    [Check("map12.props-carry-their-skin")]
    public static void PropsCarryTheirSkin()
    {
        var units = new Patch150Units();
        var props = MapLevelProps.SpawnPackets(GameMaps.HowlingAbyss).Select(packet =>
            Patch312Wire.ToClient(packet.Channel, packet.Plaintext.ToArray(), units)!).ToList();
        TestAssert.Equal(34, props.Count, "Riot's 34 props");
        string Text(byte[] packet, int at) => Encoding.ASCII.GetString(packet.AsSpan(at)[..packet.AsSpan(at).IndexOf((byte)0)]);
        foreach (var packet in props) TestAssert.Equal(183, packet.Length, "the 3.12 length");
        TestAssert.Equal(14, props.Count(packet => BinaryPrimitives.ReadInt32LittleEndian(packet.AsSpan(10)) == 1), "props in skin 1");
        var chains = props.Single(packet => Text(packet, 55) == "LevelProp_HA_AP_Chains5");
        TestAssert.Equal(1, BinaryPrimitives.ReadInt32LittleEndian(chains.AsSpan(10)), "its skin");
        TestAssert.Equal("HA_AP_Chains", Text(chains, 119), "its model");
        TestAssert.Equal(0, BinaryPrimitives.ReadInt32LittleEndian(chains.AsSpan(179)), "nothing behind the model's name");
    }

    [Check("map12.a-turret-model-carries-its-skin")]
    public static void TurretModelCarriesItsSkin()
    {
        var packet = SpellPackets.PushCharacterData(0x40000005, 13, "HA_AP_ChaosTurret", skinId: 1);
        var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.ToArray(), new Patch150Units())!;
        TestAssert.Equal("97050000400D000000020100000048415F41505F4368616F7354757272657400", Convert.ToHexString(wire), "Riot's bytes at 0.3 s");
    }

    /// <summary>Three 3.11 ARAM replays: word 0xD on the twelve Break3, 4 on Break1 and Break2.</summary>
    [Check("map12.a-destroyed-turret-stays-down")]
    public static void DestroyedTurretStaysDown()
    {
        var packet = SpellPackets.PlayAnimation(0x40000001, "Break3", lockAnimation: true, blend: false, extraFlags: SpellPackets.PlayRiot312Bit8);
        var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.ToArray(), new Patch150Units())!;
        TestAssert.Equal("B0010000400D0000000000000000000000427265616B3300", Convert.ToHexString(wire), "Riot's bytes at 777.87 s");
        var script = File.ReadAllLines(Path.Combine(AppContext.BaseDirectory, "authored-scripts", "Spells", "HowlingAbyssTurretSkinSwap.lua"));
        TestAssert.True(script.Single(line => line.Contains("AnimationName = \"Break3\"")).Contains("Riot312Bit8 = true"), "the script asks for it");
        TestAssert.False(script.Any(line => (line.Contains("\"Break1\"") || line.Contains("\"Break2\"")) && line.Contains("Riot312Bit8")), "the other two do not");
    }

    /// <summary>Three 3.11 ARAM replays: the far bridge breaks with the first kill (skin 0, its clip) and lies in ruins (skin 2) 25.05 s later.</summary>
    [Check("map12.first-blood-breaks-the-far-bridge")]
    public static void FirstBloodBreaksTheFarBridge()
    {
        var bridge = MapDefinitions.BuildingNetId("LevelProp_HA_AP_PeriphBridge");
        var sent = new List<(double At, string Name, int Value, byte Command)>();
        var now = 0.0;
        (double, string, int, byte)? Bridge(PlaintextPacket packet)
        {
            var wire = Patch312Wire.ToClient(packet.Channel, packet.Plaintext.ToArray(), new Patch150Units())!;
            if (wire[0] != 0xD1 || wire.Length != 89 || BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(77)) != bridge) return null;
            return (now, Encoding.ASCII.GetString(wire.AsSpan(5)[..wire.AsSpan(5).IndexOf((byte)0)]), BinaryPrimitives.ReadInt32LittleEndian(wire.AsSpan(81)), wire[85]);
        }
        var abyss = new HowlingAbyssScenery(new SystemRandomSource()) { Send = packet => { if (Bridge(packet) is { } seen) sent.Add(seen); } };
        void Until(double end) { for (; now < end; now = Math.Round(now + 0.1, 1)) abyss.Tick(now); }
        Until(100.0);
        TestAssert.Equal(0, sent.Count, "whole before the first blood");
        abyss.FirstBlood(now);
        TestAssert.Equal(0, abyss.ReconnectState().Select(Bridge).Count(seen => seen is { } at && at.Item3 == 2), "not in ruins yet");
        Until(110.0);
        abyss.FirstBlood(now);
        Until(300.0);
        TestAssert.Equal("100 HA_AP_PeriphBridge 0 2; 100 break1 1 0; 125.1 HA_AP_PeriphBridge 2 2",
            string.Join("; ", sent.Select(item => FormattableString.Invariant($"{item.At} {item.Name} {item.Value} {item.Command}"))), "once, as in the replays");
        TestAssert.Equal("HA_AP_PeriphBridge 2,break1 1", string.Join(',', abyss.ReconnectState().Select(Bridge).OfType<(double, string, int, byte)>()
            .Select(seen => $"{seen.Item2} {seen.Item3}")), "a returning client gets the ruins");
    }

    [Check("map12.relic-turrets-and-wind", Serial = true, TimeoutSeconds = 300)] // Serial: the match reads the process's map.
    public static void RelicTurretsAndWind()
    {
        var map12 = GameDataPaths.Default.ForMap(GameMaps.HowlingAbyss);
        GameData.ConfigureDefault(map12);
        SessionParticipantDefinition[] roster = [new(1, 0, "Order", "Annie", Team.Order), new(2, 1, "Chaos", "Annie", Team.Chaos)];
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(map12), GameData.Default,
            readySettleSeconds: 0.0, roster: roster, mapId: GameMaps.HowlingAbyss);
        try
        {
            runtime.World.Clock.SetVirtual(0.0);
            runtime.Session.CreateWorld();
            for (var index = 0; index < roster.Length; index++)
            {
                TestAssert.True(runtime.Session.Authenticate(100L + index, runtime.Session.BuildKeyCheck(roster[index].PlayerId)) is not null, "authenticate");
                runtime.Session.Spawn(100L + index);
                TestAssert.True(runtime.Session.MarkReady(100L + index), "ready");
            }
            runtime.Session.RunSchedulers();
            TestAssert.True(runtime.Session.Started, "the map 12 match starts");
            runtime.Waves!.AutomaticSpawningEnabled = false;
            var hero = runtime.Session.Participants.First().Hero!;
            hero.HeroAutoAcquire = false;
            runtime.Delivery.AddObserver(new(1UL, hero.Team, hero.NetId, new Silent(), ready: true, view: runtime.Session.Participants.First().View));
            void Until(double limit, Func<bool>? done = null)
            {
                while (runtime.World.Clock.Now() < limit && done?.Invoke() != true) { runtime.Tick(0.1); runtime.Delivery.Flush(); }
            }

            Until(0.5);
            var regen = hero.ManaRegen;
            Until(2.0);
            TestAssert.Near(2 * 0.12 + 0.00313 * hero.MaxMana, hero.ManaRegen - regen, 0.001, "two levels and the aura's mana regeneration");
            var lane = runtime.World.Entities.Values.Where(unit => unit.UnitType == UnitType.Turret).Where(turret => turret.MaxHealth < 9000.0).ToList();
            TestAssert.Equal(8, lane.Count, "lane turrets");
            foreach (var turret in lane)
            {
                // One enemy champion here, five in the replays: 250 health each.
                TestAssert.Near(250.0, turret.MaxHealth - (turret.AttackDamage > 150.0 ? 1700.0 : 1400.0), 0.01, "bonus health");
                TestAssert.Equal(1, turret.ScriptCharacterData?.SkinId ?? -1, "the whole model");
            }
            var front = lane.First(turret => turret.Team == Team.Chaos && turret.AttackDamage > 150.0);
            TestAssert.Near(166.0, front.AttackDamage, 0.01, "160 + 6 at 0:01");
            Until(65.0);
            TestAssert.Near(172.0, front.AttackDamage, 0.01, "and 6 more a minute later");
            TestAssert.Equal(19, runtime.Abyss!.ReconnectState().Count, "a returning client gets the particles, 11 start clips and the wind's 7 props");

            front.Health = front.MaxHealth * 0.67;
            Until(66.0);
            TestAssert.Equal(1, front.ScriptCharacterData!.SkinId, "still whole at 67%");
            front.Health = front.MaxHealth * 0.65;
            Until(67.0);
            TestAssert.Equal(0, front.ScriptCharacterData!.SkinId, "breaking at 65%");
            Until(73.0);
            TestAssert.Equal(2, front.ScriptCharacterData!.SkinId, "then the first damaged model");
            front.Health = front.MaxHealth * 0.32;
            Until(80.0);
            TestAssert.Equal(3, front.ScriptCharacterData!.SkinId, "the second below 33%");

            Entity? Relic() => runtime.World.Entities.Values.FirstOrDefault(unit => unit.Alive && unit.Name == "HA_AP_HealthRelic");
            Until(200.0, () => Relic() is not null);
            TestAssert.Near(190.0, runtime.World.Clock.Now(), 1.0, "the relics' first time");
            var relic = Relic()!;
            hero.Health = 100.0;
            hero.Mana = 10.0;
            hero.Waypoints.Clear();
            hero.Position = relic.Position;
            Until(runtime.World.Clock.Now() + 2.0, () => !relic.Alive);
            TestAssert.False(relic.Alive, "walking on it takes it");
            TestAssert.Equal(3, hero.Level, "an ARAM champion starts at level 3");
            TestAssert.Near(100.0 + 0.8 * 120.0, hero.Health, 3.0, "80% of 120 health at level 3");
            TestAssert.Near(130.0, hero.Mana, 3.0, "120 mana at level 3");
            Until(445.0);
            TestAssert.Near(208.0, front.AttackDamage, 0.01, "eight steps at 7:01");
            Until(550.0);
            TestAssert.Near(208.0, front.AttackDamage, 0.01, "and no ninth");
            TestAssert.Equal(0, runtime.Spells.UnitScripts!.ScriptFailures.Count(), "no script failure: " + string.Join("; ", runtime.Spells.UnitScripts!.ScriptFailures));
        }
        finally
        {
            runtime.World.Clock.UseReal();
            runtime.Dispose();
            GameData.ConfigureDefault(GameDataPaths.Default);
        }
    }
}
