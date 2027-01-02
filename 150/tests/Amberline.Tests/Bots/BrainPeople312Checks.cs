using Amberline.Core;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Tests.Bots;

/// <summary>3.12 (31 December 2026): a bot in a team of people (BotTuning.CountsPeople) and its way home (BotTuning.MindsTheWay).</summary>
public static partial class BrainChecks
{
    /// <summary>After the lane phase, a bot by itself in the middle and three people of its team along the top lane, <paramref name="apart"/> from one another.</summary>
    private static Observation AmongPeople(double apart)
    {
        var o = AfterLanes();
        o.Self.Unit.Position = new Position2(3000, 0);
        for (var i = 0; i < o.Allies.Count; i++)
        {
            o.Allies[i].Player = true;
            o.Allies[i].Position = new Position2(4000 + apart * i, 2000);
        }
        return o;
    }

    [Check("brain.312-the-bot-goes-where-the-people-are")]
    public static void TheBotGoesWhereThePeopleAre()
    {
        var order = Weighed(AmongPeople(300), BotTuning.Normal).OrdersOf(Me);
        TestAssert.Equal((TeamMind.Errand.Lane, 0, "people"), (order.Kind, order.Lane, order.Why), "three people together at the top: the bot goes there");
        TestAssert.Equal(new Position2(4300, 2000), order.At, "to their middle");
        TestAssert.True(Weighed(AmongPeople(300), BotTuning.Normal with { CountsPeople = false }).OrdersOf(Me).Why != "people", "without the rule it does not count them");
        TestAssert.True(Weighed(AmongPeople(2500), BotTuning.Normal).OrdersOf(Me).Why != "people", "people each on his own are no band to follow");
        var bots = AmongPeople(300);
        foreach (var a in bots.Allies) a.Player = false;
        TestAssert.Equal(Weighed(bots, BotTuning.Normal with { CountsPeople = false }).OrdersOf(Me), Weighed(bots, BotTuning.Normal).OrdersOf(Me), "a team of bots plays as before");
    }

    [Check("brain.312-no-siege-alone-while-the-people-are-elsewhere")]
    public static void NoSiegeAloneWhileThePeopleAreElsewhere()
    {
        static TeamMind.Errand Goes(BotTuning tuning, int defenders)
        {
            var o = AmongPeople(300);
            o.Self.Unit.Position = new Position2(6500, 0);
            (o.Self.Unit.AttackDamage, o.Self.Unit.Health, o.Self.Unit.MaxHealth) = (400, 4000, 4000);
            for (var i = 0; i < 8; i++) o.Minions.Add(Minion((uint)(20 + i), Team.Order, 6900 + 20 * i));
            for (var i = 0; i < defenders; i++) o.Enemies.Add(Hero((uint)(77 + i), 8000, health: 100));
            for (var i = defenders; i < 5; i++) o.DeadEnemies.Add((uint)(77 + i));
            o.EnemiesDead = 5 - defenders;
            return Weighed(o, tuning).OrdersOf(Me).Kind;
        }
        TestAssert.Equal(TeamMind.Errand.Press, Goes(BotTuning.Normal with { CountsPeople = false }, 1), "without the rule it goes for the defended turret by itself");
        TestAssert.True(Goes(BotTuning.Normal, 1) != TeamMind.Errand.Press, "with it, it leaves it");
        TestAssert.Equal(TeamMind.Errand.Press, Goes(BotTuning.Normal, 0), "a turret nobody defends is taken all the same");
    }

    [Check("brain.312-the-walk-home-is-a-retreat-with-an-enemy-at-hand")]
    public static void TheWalkHomeIsARetreatWithAnEnemyAtHand()
    {
        static string Why(BotTuning tuning, double enemy, bool person = true)
        {
            var o = AfterLanes();
            o.Self.Unit.Position = new Position2(3000, 0);
            o.Allies[0].Player = person;
            o.Self.Unit.Health = 0.2 * o.Self.Unit.MaxHealth;
            o.Mind = Weighed(o, tuning);
            var brain = new UtilityBrain(0, tuning);
            Run(brain, o);
            o.Time += 0.5;
            o.Enemies.Add(Hero(77, enemy, health: 600));
            o.Mind.See(o);
            Run(brain, o);
            return brain.RetreatWhy;
        }
        TestAssert.Equal("homeward", Why(NoHand, 3900), "an enemy 900 away: it plays as one that retreats");
        TestAssert.True(Why(NoHand with { MindsTheWay = false }, 3900) != "homeward", "without the rule it walks on");
        TestAssert.True(Why(NoHand, 3900, person: false) != "homeward", "nor does a team of bots alone play otherwise than before");
        TestAssert.True(Why(NoHand, 5500) != "homeward", "nor does an enemy far off stop the trip");
    }
}
