using Amberline.Core;
using Amberline.Core.Buffs;

namespace Amberline.Simulation.Spells;

/// <summary>
/// Patch 3.12: the champion slots whose charges a buff of the older scripts counts. The 3.12 client keeps the charges on the slot itself (records with
/// <c>MaxAmmo</c>): it takes one off at each cast and refuses the next cast at zero until the server says a charge is back (S2C_AmmoUpdate). Riot's
/// servers sent that packet and never these buffs (replays 3.11 to 3.13: Akali 4 games, Corki 5, Teemo 2, Zyra 5, Heimerdinger 1). Vi's Excessive
/// Force keeps its own count (150/scripts, <c>BBSetSpellAmmo312</c>).
/// </summary>
public static class SpellCharges312
{
    /// <param name="Slot">The champion slot.</param>
    /// <param name="Hidden">Stacks of the buff that are not charges: an ammo buff keeps one so that it lives at zero charge.</param>
    /// <param name="Timer">The buff that times the next charge, when it is not the counting buff itself.</param>
    public sealed record Source(int Slot, int Hidden, string? Timer = null);

    private static readonly Dictionary<string, Source> Sources = new(StringComparer.OrdinalIgnoreCase)
    {
        ["AkaliShadowDance"] = new(3, 1), ["MissileBarrage"] = new(3, 1), ["TeemoMushrooms"] = new(3, 1), ["ZyraSeedCharge"] = new(1, 1),
        ["HeimerdingerTurretReady"] = new(0, 0, "HeimerdingerTurretTimer"),
    };

    // A full slot's buff lasts 25 000 s in the scripts: no charge is on its way.
    private const double Endless = 20000;

    /// <summary>The slot whose charges the buff counts, or null.</summary>
    public static Source? Of(string buffName) => Sources.GetValueOrDefault(buffName);

    /// <summary>The slot whose next charge the buff times, or null.</summary>
    public static Source? TimedBy(string buffName) => Sources.Values.FirstOrDefault(source => string.Equals(source.Timer, buffName, StringComparison.OrdinalIgnoreCase));

    /// <summary>The seconds left before the next charge and the seconds it takes; 0 and 0 when none is on its way.</summary>
    public static (double Remaining, double Total) Recharge(Entity unit, BuffState buff, Source source)
    {
        var timer = source.Timer is null ? buff : unit.Buffs.FirstOrDefault(other => other.HasName(source.Timer) && other.ExpiresAt > 0);
        return timer is null || timer.TimerSpan >= Endless ? (0, 0) : (Math.Max(0.0, timer.ExpiresAt), timer.TimerSpan);
    }
}
