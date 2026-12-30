using Amberline.Core;
using Amberline.Simulation;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Replication;
using Amberline.Network.Sessions;
using Amberline.Simulation.Maps;
using Amberline.Simulation.Movement;

namespace Amberline.Tests.Core;

/// <summary>3.12: the Twisted Treeline's health relic (NeutralMinionSpawn camp 7), walked on and not fought, and the two altars' tier.</summary>
public static class Map10RelicChecks
{
    private sealed class Silent : IReplicationTransport
    {
        public List<byte[]> Packets { get; } = [];
        public void Send(PlaintextPacket packet) => Packets.Add(packet.Plaintext.ToArray());
    }

    [Check("map10.relic-is-picked-up-and-two-altars-raise-bonus-damage-only", Serial = true, TimeoutSeconds = 300)] // Serial: the match reads the process's map.
    public static void RelicIsPickedUp()
    {
        var map10 = GameDataPaths.Default.ForMap(GameMaps.TwistedTreeline2012);
        GameData.ConfigureDefault(map10);
        SessionParticipantDefinition[] roster = [new(1, 0, "Order", "Annie", Team.Order), new(2, 1, "Chaos", "Annie", Team.Chaos)];
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(map10), GameData.Default,
            readySettleSeconds: 0.0, roster: roster, mapId: GameMaps.TwistedTreeline2012);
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
            TestAssert.True(runtime.Session.Started, "the map 10 match starts");
            runtime.Waves!.AutomaticSpawningEnabled = false;
            var hero = runtime.Session.Participants.First().Hero!;
            hero.HeroAutoAcquire = false;
            Entity? Relic() => runtime.Jungle!.MembersForCamp(7).Select(member => member.Entity).FirstOrDefault(unit => unit.Alive);
            var view = runtime.Session.Participants.First();
            var client = new Silent();
            runtime.Delivery.AddObserver(new(1UL, hero.Team, hero.NetId, client, ready: true, view: view.View));
            bool Got(string effect) => client.Packets.Any(packet =>
                packet.AsSpan().IndexOf(BitConverter.GetBytes(SpellPackets.BuffNameHash(effect))) >= 0);
            void Until(double limit, Func<bool> done)
            {
                while (runtime.World.Clock.Now() < limit && !done()) { runtime.Tick(0.1); runtime.Delivery.Flush(); }
            }
            bool Has(string buff) => hero.Buffs.Any(state => state.Name == buff);

            Until(150.0, () => Relic() is not null);
            var relic = Relic();
            TestAssert.True(relic is { Name: "TT_Relic" }, "the relic is up");
            TestAssert.Near(0.0, Math.Abs(relic!.Position.X - TwistedTreelineScript.RelicPlace.X) + Math.Abs(relic.Position.Z - TwistedTreelineScript.RelicPlace.Z), 1.0,
                "in the middle of the map");
            runtime.Tick(0.1);
            TestAssert.False(runtime.Combat.CanAttackIgnoringRange(hero, relic), "nobody attacks it");
            // The relic is NoRender: the two effects are all there is to see. A champion comes to it later than its spawn.
            Until(runtime.World.Clock.Now() + 5.0, () => false);
            TestAssert.False(Got("tt_heal_rune"), "out of sight at its spawn");
            hero.Waypoints.Clear();
            hero.Position = new Position2(relic.Position.X - 500.0, relic.Position.Z);
            Until(runtime.World.Clock.Now() + 0.5, () => false);
            TestAssert.True(Got("tt_heal_runewell"), "the well's glow reaches the late client");
            TestAssert.True(Got("tt_heal_rune"), "and so does the plus sign");
            hero.Health = 100.0;
            hero.Mana = 10.0;
            var speed = hero.Speed;
            hero.Waypoints.Clear();
            hero.Position = relic.Position;
            var taken = runtime.World.Clock.Now();
            Until(taken + 2.0, () => !relic.Alive);
            Console.WriteLine($"relic taken in {runtime.World.Clock.Now() - taken:0.0} s: health {hero.Health:0.#}, mana {hero.Mana:0.#}, speed {speed:0.#} -> {hero.Speed:0.#}");
            TestAssert.False(relic.Alive, "walking on it takes it");
            TestAssert.Near(194.0, hero.Health, 10.0, "94 health at level 1");
            TestAssert.Near(100.0, hero.Mana, 10.0, "90 mana at level 1");
            runtime.HeroStats.SettleStats(hero); // His next update.
            TestAssert.True(Has("TT_SpeedShrine_Buff") && hero.Speed > speed * 1.1, "and gives the speed bonus");
            Until(taken + 7.0, () => false);
            TestAssert.False(Has("TT_SpeedShrine_Buff"), "which ends after 5 s");
            Until(taken + 88.0, () => false);
            TestAssert.True(Relic() is null, "not back before 90 s");
            hero.Position = new Position2(3000.0, 7000.0);
            Until(taken + 93.0, () => Relic() is not null);
            TestAssert.True(Relic() is not null, "back after 90 s");

            // "+10% Bonus Attack Damage" (the client's tooltip): the base is left out.
            var script = (runtime.Dependencies.Simulation as ProductionSimulationDriver)?.MapScript?.Target as TwistedTreelineScript;
            double DamageWith(int? item)
            {
                hero.Inventory = [item is { } id ? new InventorySlot(id) : null, null, null, null, null, null];
                runtime.HeroStats.Refresh(hero, push: false);
                Until(runtime.World.Clock.Now() + 1.0, () => false);
                return hero.AttackDamage;
            }
            var sword = DamageWith(1038);
            var before = DamageWith(null);
            TestAssert.True(sword > before + 20.0, $"the sword's damage ({before:0.#} -> {sword:0.#})");
            foreach (var altar in script!.Altars)
            {
                hero.Position = altar.Position;
                Until(runtime.World.Clock.Now() + 12.0, () => altar.Owner == Team.Order);
            }
            Until(runtime.World.Clock.Now() + 1.0, () => false);
            TestAssert.True(Has("TreelineMasterBuffT2"), "both altars: tier 2");
            TestAssert.Near(before, hero.AttackDamage, 0.01, "a champion without bonus damage gains none");
            TestAssert.Near(before + 1.1 * (sword - before), DamageWith(1038), 0.01, "the sword's damage counts for 10% more");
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
