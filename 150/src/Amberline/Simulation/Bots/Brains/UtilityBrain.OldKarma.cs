using Amberline.Core;
using Amberline.Data;
using static Amberline.Simulation.Bots.Brains.MinimalBrain;

namespace Amberline.Simulation.Bots.Brains;

// The added champion (AddedChampions.OldKarma): Karma as she was before V3.5, played as the 1.0.0.150 line's bots play her.
public sealed partial class UtilityBrain
{
    /// <summary>
    /// KarmaChakra swaps her Q, W and E for their empowered forms (...C) for 8 seconds, and has two charges. Heavenly Wave then also heals the allies in
    /// its cone, Spirit Bond doubles its slow and haste, Soul Shield also deals damage to the enemies within 500 of the shielded unit.
    /// She casts Mantra only for one of these, then casts that one: Soul Shield on an ally (or herself) being hit with an enemy champion within 500 of
    /// it; Heavenly Wave with an enemy champion in its cone and an ally in it under 70%; Spirit Bond on the hero her all-in chases or the one chasing
    /// her when she flees.
    /// </summary>
    private bool OldMantra(Observation o, List<BrainAction> acts)
    {
        var me = o.Self.Unit;
        if (me.Dead || o.Self.Casting || o.Self.Champion != AddedChampions.OldKarma) return false;
        var spells = o.Self.Spells;
        var on = spells[0].Name.EndsWith("C", StringComparison.Ordinal) && spells[0].Name.StartsWith("Karma", StringComparison.Ordinal);
        if (on)
        {
            // The planned follow-up first; else whichever empowered spell has its use now; else the usual rules (a spell still beats none).
            var plans = _mantraSlot >= 0 && o.Time < _mantraUntil ? new[] { _mantraSlot, 2, 0, 1 } : new[] { 2, 0, 1 };
            foreach (var slot in plans.Distinct())
                if (OldMantraUse(o, slot) is BrainAction act)
                {
                    acts.Add(act);
                    _slotTried[slot] = o.Time;
                    _mantraSlot = -1;
                    Task = $"mantra-{slot}";
                    return true;
                }
            return false;
        }
        var r = spells[Ultimate];
        if (!r.Ready || r.Rank == 0 || r.Name != "KarmaChakra" || o.Time - _slotRefused[Ultimate] < 2.0 || o.Time - _slotTried[Ultimate] < 1.0) return false;
        foreach (var slot in new[] { 2, 0, 1 })
        {
            if (!spells[slot].Ready || spells[slot].Rank == 0) continue;
            if (OldMantraUse(o, slot) is not BrainAction) continue;
            acts.Add(BrainAction.Cast(Ultimate, me.Position, me.Id));
            _slotTried[Ultimate] = o.Time;
            _mantraSlot = slot;
            _mantraUntil = o.Time + 3.0;
            Task = $"mantra-for-{slot}";
            return true;
        }
        return false;
    }

    /// <summary>Whether an empowered Karma spell has its use now, and the cast (the same test before Mantra and after it).</summary>
    private BrainAction? OldMantraUse(Observation o, int slot)
    {
        var me = o.Self.Unit;
        var s = o.Self.Spells[slot];
        if (!s.Ready || s.Rank == 0) return null;
        bool Hit(UnitView u) => o.Enemies.Any(x => !x.Dead && x.AttackTarget == u.Id && Distance(x.Position, u.Position) < 900.0) ||
            o.Structures.Any(t => t.Kind == UnitKind.Turret && t.Team != me.Team && !t.Dead && t.AttackTarget == u.Id);
        switch (slot)
        {
            case 2:
            {
                var range = Math.Max(EffectiveRange(s), 650.0);
                UnitView? best = null;
                var bestCount = 0;
                foreach (var u in o.Allies.Prepend(me))
                {
                    if (u.Dead || u.Kind != UnitKind.Hero || Distance(u.Position, me.Position) > range + u.Radius || !Hit(u)) continue;
                    var count = o.Enemies.Count(x => !x.Dead && x.Kind == UnitKind.Hero && x.Targetable && Distance(x.Position, u.Position) <= 500.0);
                    if (count > bestCount || (count == bestCount && best is not null && u.HealthFraction < best.HealthFraction)) { best = u; bestCount = count; }
                }
                return best is null || bestCount == 0 ? null : BrainAction.Cast(slot, best.Position, best.Id);
            }
            case 0:
            {
                var reach = Math.Max(EffectiveRange(s), 400.0) + Math.Max(s.Radius, 0.0) * 0.5;
                foreach (var e in o.Enemies)
                {
                    if (e.Dead || e.Kind != UnitKind.Hero || !e.Targetable || Distance(e.Position, me.Position) > reach) continue;
                    var hurt = o.Allies.Prepend(me).Any(a => !a.Dead && a.Kind == UnitKind.Hero && a.HealthFraction < 0.7 &&
                        Distance(a.Position, me.Position) <= reach && Angle(me.Position, e.Position, a.Position) <= 30.0);
                    if (hurt) return Aim(o, s, e);
                }
                return null;
            }
            case 1:
            {
                var range = EffectiveRange(s);
                if (_option == Option.Allin && Enemy(o, _focus) is { Kind: UnitKind.Hero, Targetable: true } chased &&
                    Distance(chased.Position, me.Position) <= range + chased.Radius && Distance(chased.Position, me.Position) > me.AttackRange)
                    return BrainAction.Cast(slot, chased.Position, chased.Id);
                if (_option == Option.Retreat && o.Enemies.Where(x => !x.Dead && x.Kind == UnitKind.Hero && x.Targetable &&
                        Distance(x.Position, me.Position) <= range + x.Radius).OrderBy(x => Distance(x.Position, me.Position)).FirstOrDefault() is { } chaser)
                    return BrainAction.Cast(slot, chaser.Position, chaser.Id);
                return null;
            }
        }
        return null;
    }

    /// <summary>The angle in degrees at <paramref name="from"/> between the directions to <paramref name="a"/> and <paramref name="b"/>.</summary>
    private static double Angle(Position2 from, Position2 a, Position2 b)
    {
        double ax = a.X - from.X, az = a.Z - from.Z, bx = b.X - from.X, bz = b.Z - from.Z;
        var la = Math.Sqrt(ax * ax + az * az);
        var lb = Math.Sqrt(bx * bx + bz * bz);
        if (la < 1.0 || lb < 1.0) return 0.0;
        return Math.Acos(Math.Clamp((ax * bx + az * bz) / (la * lb), -1.0, 1.0)) * 180.0 / Math.PI;
    }
}
