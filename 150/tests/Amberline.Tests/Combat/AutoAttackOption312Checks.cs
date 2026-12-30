using Amberline.Core;
using Amberline.Network.Protocol;
using Amberline.Network.Sessions;
using Amberline.Data;

namespace Amberline.Tests;

/// <summary>
/// The 3.12 client's "Auto attack" option (C2S_UpdateGameOptions, 46 [net id] [on]). The client sends it when it creates its hero, so a
/// player who loads faster than the others sends it before the match starts.
/// </summary>
public static class AutoAttackOption312Checks
{
    [Check("session.312-auto-attack-option-holds-from-the-loading-screen")]
    public static void SentBeforeTheStart()
    {
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.LoadDefault(), readySettleSeconds: 0);
        var session = runtime.Session;
        session.ClientWire150 = true;
        runtime.World.Clock.SetVirtual(0);
        void Option(int seat, bool on)
        {
            var hero = session.Participants[seat].Hero!;
            var packet = new byte[] { 0x46, 0, 0, 0, 0, (byte)(on ? 1 : 0) };
            BitConverter.GetBytes(hero.NetId).CopyTo(packet, 1);
            session.Receive((long)session.Participants[seat].PlayerId, 1, packet, runtime.Dependencies.Gameplay);
        }
        void Join(int seat)
        {
            var player = (long)session.Participants[seat].PlayerId;
            session.Authenticate(player, session.BuildKeyCheck(session.Participants[seat].PlayerId));
            session.Spawn(player);
            session.MarkReady(player);
        }
        try
        {
            Join(0);
            TestAssert.True(session.Participants[0].Hero!.AutoAcquireOption, "on until the client says otherwise");
            Option(0, on: false);
            TestAssert.False(session.Started, "the other player is still loading");
            TestAssert.False(session.Participants[0].Hero!.AutoAcquireOption, "off, told before the start");
            Join(1);
            session.RunSchedulers();
            TestAssert.True(session.Started, "the match starts");
            TestAssert.False(session.Participants[0].Hero!.AutoAcquireOption, "still off once it started");
            TestAssert.True(session.Participants[1].Hero!.AutoAcquireOption, "the other player's is its own");
            Option(0, on: true);
            TestAssert.True(session.Participants[0].Hero!.AutoAcquireOption, "on again during the match");
            Option(0, on: false);
            TestAssert.False(session.Participants[0].Hero!.AutoAcquireOption, "and off");
        }
        finally { runtime.World.Clock.UseReal(); }
    }

    [Check("attacks.312-auto-attack-option-off")]
    public static void Off()
    {
        TestAssert.True(Damage(null, on: true) > 0, "on: an idle hero attacks the enemy in reach");
        TestAssert.Equal(0.0, Damage(null, on: false), "off: she does not");
        TestAssert.Equal(0.0, Damage(2, on: false), "off: nor after a walk");
        TestAssert.Equal(0.0, Damage(1, on: false), "off: nor once the hold key is released");
        TestAssert.True(Damage(3, on: false) > 0, "off: an attack order still fights");
        TestAssert.True(Damage(7, on: false) > 0, "off: so does an attack-move");
        TestAssert.Equal(0.0, Damage(3, on: false, second: true), "off: the target of an attack order dead, she takes no other");
    }

    /// <summary>What Ashe deals in 8 s to an enemy 400 away after an order; <paramref name="second"/>: to that enemy once the one she was sent at died.</summary>
    private static double Damage(byte? order, bool on, bool second = false)
    {
        using var match = new BbM3.Match("Ashe", foeChampion: "Orianna");
        var hero = match.Hero;
        match.Foe.MaxHealth = match.Foe.Health = 50000;
        match.Foe.Position = new Position2(hero.Position.X + 400, hero.Position.Z);
        hero.AutoAcquireOption = on;
        hero.HeroAutoAcquire = true;
        var target = match.Foe;
        if (second)
        {
            target = BbM3.Enemy(match, "Prey", new Position2(hero.Position.X, hero.Position.Z + 300));
        }
        var view = match.Runtime.Session.Participants[0].View;
        foreach (var unit in new[] { match.Foe, target }) { view.Known.Add(unit.NetId); view.Visible.Add(unit.NetId); }
        if (order is { } kind)
        {
            var point = kind == 2 ? new Position2(hero.Position.X + 50, hero.Position.Z + 50) : target.Position;
            var packet = ClientGameplayPackets.MoveOrder(hero.NetId, kind, point, kind == 3 ? target.NetId : 0u);
            TestAssert.True(match.Runtime.Session.DispatchGameplay(1, 1, packet.Plaintext.Span, match.Runtime.Dependencies.Gameplay), $"order {kind}");
        }
        if (second)
        {
            match.Advance(0.2);
            match.Runtime.Combat.Kill(target);
        }
        var health = match.Foe.Health;
        match.Advance(8);
        return health - match.Foe.Health;
    }
}
