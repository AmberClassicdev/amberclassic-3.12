using Amberline.Core;
using Amberline.Network.Protocol;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Batch 894 (18 November 2026, owner: "deeply double-check all the champions that were added since 126"): pins of the real-play cases the audit of
/// Sejuani, Jax and Sivir (1.0.0.132) found working, so the shipped behaviour stays as measured. Record:
/// 132/docs/maintenance/2026-11-18-batch-894-audit-sejuani-jax-sivir.md.
/// </summary>
public static class BbB894AuditChecks
{
    private static void Attack(Match match, Entity target)
    {
        // The order names a unit the player's client sees (the dispatcher's check).
        var view = match.Runtime.Session.Participants[0].View;
        view.Known.Add(target.NetId);
        view.Visible.Add(target.NetId);
        var order = ClientGameplayPackets.MoveOrder(match.Hero.NetId, 3, target.Position, target.NetId);
        TestAssert.True(match.Runtime.Session.DispatchGameplay(1, 1, order.Plaintext.Span, match.Runtime.Dependencies.Gameplay), "the attack order");
    }

    /// <summary>
    /// JaxPassive's BuffOnHitUnit counts the hits in JaxRelentlessAssaultDebuff and adds JaxRelentlessAttack (the override attack) on the second;
    /// the count it compares is the one read before the adds, and the third hit's own BuffOnHitUnit must still see JaxRelentlessAttack (its damage
    /// runs inside the override's TargetExecute, before that removes the buff). Read any other way the cycle drifts to every second hit.
    /// </summary>
    [Check("scripting.b894-jax-grandmasters-might-magic-lands-on-every-third-hit-of-a-chain")]
    public static void JaxMagicHitEveryThirdHit()
    {
        using var match = new Match("Jax", foeChampion: "Ezreal");
        match.Hero.Level = 6;
        match.Learn(1);
        match.Refill();
        match.Foe.Position = new Position2(match.Hero.Position.X + 120, match.Hero.Position.Z);
        match.Foe.MaxHealth = match.Foe.Health = 50000;
        Attack(match, match.Foe);
        for (var step = 0; step < 400 && HitsOn(match, "Foe").Count(hit => hit.Kind == "Basic") < 9; step++) match.Advance(Step);
        var hits = HitsOn(match, "Foe");
        var basics = hits.Where(hit => hit.Kind == "Basic").Select(hit => hit.At).ToList();
        TestAssert.True(basics.Count >= 9, $"nine swings land (saw {basics.Count})");
        var magic = hits.Where(hit => hit.Kind == "Spell").ToList();
        TestAssert.Equal(3, magic.Count, "three magic hits in nine swings: " + string.Join(" | ", hits.Select(hit => $"{hit.At:0.00} {hit.Kind}")));
        for (var k = 0; k < 3; k++)
            TestAssert.Near(basics[3 * k + 2], magic[k].At, 1e-6, $"magic hit {k + 1} rides swing {3 * k + 3}");
        TestAssert.Near(100.0, magic[0].Raw, 0.01, "JaxRelentlessAttack DamageByLevel 100 at rank one, no ability power");
        TestAssert.Equal(6, Buff(match.Hero, "JaxRelentlessAssaultAS")?.Stacks ?? 0, "the attack-speed stacks stop at UltStacks 6");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failed");
    }
}
