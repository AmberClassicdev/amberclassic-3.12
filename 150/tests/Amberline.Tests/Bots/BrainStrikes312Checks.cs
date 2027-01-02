using Amberline.Core;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Tests.Bots;

/// <summary>3.12 (31 December 2026): bots stay in their lane (BotTuning.StaysInLane) and strike on their way back (BotTuning.FiresBack).</summary>
public static partial class BrainChecks
{
    [Check("brain.312-a-crashed-wave-is-no-trip-home-in-full-health")]
    public static void ACrashedWaveIsNoTripHomeInFullHealth()
    {
        static bool GoesHome(BotTuning tuning, double health, double gold)
        {
            var o = Rift(hp: health, at: 3000);
            o.Time = 300.0;
            o.Self.Gold = gold;
            o.Self.UsesMana = true;
            // Enough for its spells, short of the third it wants for the next wave.
            (o.Self.Unit.Mana, o.Self.Unit.MaxMana) = (90, 300);
            o.Mind = Weighed(o, tuning);
            var brain = new UtilityBrain(0, tuning);
            o.Minions.Add(Minion(20, Team.Chaos, 3400, health: 300));
            Run(brain, o);
            o.Minions.Clear();
            var acts = new List<BrainAction>();
            for (var i = 0; i < 4 && acts.All(a => a is not { Kind: BrainActionKind.Cast, Slot: BrainPackets.RecallSlot }); i++)
            {
                o.Time += 1.0;
                acts = Run(brain, o);
            }
            return brain.Task == "recall";
        }
        TestAssert.True(GoesHome(NoHand with { StaysInLane = false }, 1.0, 100), "without the rule it goes home in full health with nothing to buy");
        TestAssert.True(!GoesHome(NoHand, 1.0, 100), "with it, it stays");
        TestAssert.True(GoesHome(NoHand, 0.5, 100), "hurt, it goes");
        TestAssert.True(GoesHome(NoHand, 1.0, 900), "with gold to spend, it goes");
    }

    [Check("brain.312-a-ranged-bot-strikes-as-it-retreats")]
    public static void ARangedBotStrikesAsItRetreats()
    {
        static bool Strikes(BotTuning tuning, double gap, bool melee = false, double health = 0.6)
        {
            var o = Rift(hp: health, at: 3000);
            o.Time = 300.0;
            for (var i = 0; i < 3; i++)
            {
                var e = Hero((uint)(77 + i), 3000 + gap + 10 * i, health: 600);
                (e.AttackRange, e.Melee, e.AttackDamage) = (125, true, 60);
                o.Enemies.Add(e);
            }
            if (melee) (o.Self.Unit.Melee, o.Self.Unit.AttackRange) = (true, 125);
            var brain = new UtilityBrain(0, tuning);
            var acts = Run(brain, o);
            if (health > 0.3 && !melee) TestAssert.True(brain.RetreatWhy.Length > 0, "three against one: a retreat");
            return acts.Any(a => a.Kind == BrainActionKind.Attack && a.Target is >= 77 and < 80);
        }
        TestAssert.True(!Strikes(NoHand with { FiresBack = false }, 580), "without the rule it only walks");
        TestAssert.True(Strikes(NoHand, 580), "with it, it strikes the one in its reach whom it can outrun");
        TestAssert.True(!Strikes(NoHand, 300), "not with one about to hit it");
        TestAssert.True(!Strikes(NoHand, 580, health: 0.2), "nor nearly dead");
        TestAssert.True(!Strikes(NoHand, 580, melee: true), "nor one that fights hand to hand");
    }
}
