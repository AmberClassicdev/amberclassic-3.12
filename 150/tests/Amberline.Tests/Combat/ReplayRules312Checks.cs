using Amberline.Core;
using Amberline.Network.Sessions;

namespace Amberline.Tests;

/// <summary>Rules read by playing recorded 3.11 to 3.13 games again on this server and comparing the two event streams.</summary>
public static partial class ChampionLiveRegressionChecks
{
    [Check("rules-312-server-step")]
    public static void ServerStep312() =>
        TestAssert.Near(0.2592, Math.Ceiling(0.25 / MatchRuntime.FrameSeconds) * MatchRuntime.FrameSeconds, 1e-9,
            "a 0.25 s pass falls every 8 frames of 0.0324 s (28 667 intervals in seven replays: 0.259 to 0.260 s)");

    [Check("rules-312-dorans-shield-blocks-before-armor")]
    public static void DoransShieldBlocksBeforeArmor312()
    {
        using var match = new Match("Annie", Team.Order);
        var hero = match.Hero(0);
        var foe = match.Hero(1);
        double Hit(Entity from, Entity to, DamageSourceKind kind)
        {
            to.Health = to.MaxHealth;
            to.Armor = 100;
            var before = to.Health;
            TestAssert.True(match.Runtime.Combat.ApplyHit(from.NetId, to.NetId, 108, DamageType.Physical, kind), "the hit lands");
            return before - to.Health;
        }
        TestAssert.Near(54, Hit(hero, foe, DamageSourceKind.Basic), 1e-6, "without the shield");
        foe.Inventory = [new(1054), null, null, null, null, null];
        match.Runtime.HeroStats.Refresh(foe);
        match.Runtime.Tick(0.01);
        TestAssert.Near(50, Hit(hero, foe, DamageSourceKind.Basic), 1e-6, "8 off the 108, then the armor");
        TestAssert.Near(54, Hit(hero, foe, DamageSourceKind.Spell), 1e-6, "spells are not blocked");
    }

    /// <summary>Sheen is armed when the spell leaves (Mystic Shot's windup is 0.25 s), not when the key is pressed.</summary>
    [Check("rules-312-sheen-is-armed-at-the-cast-frame")]
    public static void SheenArmsAtTheCastFrame312()
    {
        using var match = new Match("Ezreal", Team.Order);
        var hero = match.Hero(0);
        var foe = match.Hero(1);
        hero.Inventory = [new(3057), null, null, null, null, null];
        match.Runtime.HeroStats.Refresh(hero);
        match.Runtime.Tick(0.01);
        match.Cast(0, 0, foe);
        bool Armed() => hero.Buffs.Any(b => b.Name == "Sheen");
        match.Runtime.Tick(0.1);
        TestAssert.False(Armed(), "not during the windup");
        // 0.35 s: the missile has left (0.25 s) and has not reached the foe yet; Mystic Shot's hit applies Sheen and takes it off.
        match.Runtime.Tick(0.25);
        TestAssert.True(Armed(), "armed once the missile has left");
    }
}
