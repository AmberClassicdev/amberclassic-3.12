using System.Buffers.Binary;
using System.Globalization;
using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Patch notes V3.02 and V3.03: the effect the next attack carries is no longer consumed when attacking wards; the attack after it has it.</summary>
public static class WardKeep312Checks
{
    [Check("authored312.an-attack-on-a-ward-keeps-the-empowered-attack")]
    public static void AttackOnAWardKeepsTheEmpoweredAttack()
    {
        // champion, spells cast first, item, attacks made first on the champion, damage kind of the bonus (null: in the attack itself)
        foreach (var (champion, spells, item, before, kind) in new (string, string, int, int, string?)[]
                 {
                     ("Ashe", "W", 3057, 0, null), ("Ashe", "W", 3078, 0, null), ("Ashe", "W", 3025, 0, null), ("Ashe", "W", 3100, 0, "Proc"),
                     ("Caitlyn", "", 0, 5, null), ("Sona", "QQQ", 0, 0, "Spell"), ("Nami", "E", 0, 2, "Proc"),
                     ("Thresh", "", 0, 0, "Proc"),
                 })
        {
            var name = $"{champion} {item}";
            using var match = new Match(champion, foeChampion: "Sivir");
            var hero = match.Hero;
            for (var level = 2; level <= 18; level++) { hero.Level = level; match.Module.Router!.OnLevelChanged(hero); }
            for (var slot = 0; slot < 4; slot++)
                for (var rank = 1; rank <= (slot == 3 ? 3 : 5); rank++) { hero.SpellRanks[slot] = rank; match.Module.OnRankUp(match.Runtime.Spells, hero, slot, rank); }
            match.Foe.Position = new Position2(7150, 7000);
            match.Ally.Position = new Position2(3000, 9000);
            match.Refill();
            match.Foe.Inventory = [new InventorySlot(2044), null, null, null, null, null];
            hero.Inventory = [item == 0 ? null : new InventorySlot(item), new InventorySlot(2043), null, null, null, null];
            match.Runtime.HeroStats.Refresh(match.Foe, push: false);
            match.Runtime.HeroStats.Refresh(hero, push: false);
            match.Advance(0.5);
            TestAssert.True(PlaceWard(match, 2, match.Foe, 4, new Position2(7100, 7050)), $"{name}: the foe places a ward");
            match.Advance(0.3);
            TestAssert.True(PlaceWard(match, 0, hero, 5, new Position2(7050, 6950)), $"{name}: the hero places a ward that sees it");
            match.Advance(0.6);
            var ward = match.Runtime.World.Entities.Values.Single(unit => unit.IsWard && unit.Team != hero.Team);
            foreach (var spell in spells)
            {
                match.Refill();
                match.Foe.Health = match.Foe.MaxHealth = 10000;
                if (!match.Cast("QWER".IndexOf(spell), hero)) match.Cast("QWER".IndexOf(spell), match.Foe);
                match.Advance(0.6);
            }
            for (var i = 0; i < before; i++) Swing(match, match.Foe, name);
            ward.Health = ward.MaxHealth = 90;
            match.Advance(champion == "Thresh" ? 10.0 : 0.0);
            match.Log.Hits.Clear();
            Swing(match, ward, name);
            Swing(match, match.Foe, name);
            Swing(match, match.Foe, name);
            var foe = HitsOn(match, "Foe");
            if (champion == "Thresh")
            {
                var extra = foe.Where(hit => hit.Kind == kind).Select(hit => hit.Raw).ToArray();
                TestAssert.True(extra[0] > extra[1] * 2.0, $"{name}: Flay's charge is whole after the ward ({extra[0]:0.#} then {extra[1]:0.#})");
            }
            else if (kind is not null) TestAssert.True(foe.Any(hit => hit.Kind == kind), $"{name}: the bonus is dealt after the ward");
            else
            {
                var attacks = foe.Where(hit => hit.Kind == "Basic").Select(hit => hit.Raw).ToArray();
                TestAssert.True(attacks[0] > attacks[1] * 1.2, $"{name}: the attack after the ward has the bonus ({attacks[0]:0.#} then {attacks[1]:0.#})");
            }
        }
    }

    private static List<(double Raw, string Kind)> HitsOn(Match match, string victim) =>
        match.Log.Hits.Where(line => line.Contains("->" + victim + " ", StringComparison.Ordinal)).Select(line =>
        {
            var parts = line.Split(' ');
            return (double.Parse(parts.First(part => part.StartsWith("raw=", StringComparison.Ordinal))[4..], CultureInfo.InvariantCulture), parts[4]);
        }).ToList();

    private static void Swing(Match match, Entity target, string name)
    {
        match.Foe.Health = match.Foe.MaxHealth;
        var queued = false;
        for (var step = 0; step < 80 && !queued; step++)
        {
            queued = match.Runtime.Combat.QueueBasicAttack(match.Hero, target);
            if (!queued) match.Advance(0.05);
        }
        TestAssert.True(queued, $"{name}: the attack on {target.Name} is queued (cooldown {match.Hero.AttackCooldown:0.##})");
        match.Advance(0.45);
    }

    private static bool PlaceWard(Match match, int seat, Entity caster, int slot, Position2 point)
    {
        var request = new byte[34];
        request[0] = 0xA3;
        request[5] = (byte)(slot << 1);
        BinaryPrimitives.WriteUInt32LittleEndian(request.AsSpan(1), caster.NetId);
        foreach (var offset in new[] { 6, 18 })
        {
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(offset), (float)point.X);
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(offset + 8), (float)point.Z);
        }
        var accepted = false;
        match.Runtime.Session.Receive(seat + 1, 1, match.Runtime.Cipher.Encrypt(request), context => accepted = match.Runtime.Dependencies.Gameplay(context));
        match.Runtime.Delivery.Flush();
        return accepted;
    }
}
