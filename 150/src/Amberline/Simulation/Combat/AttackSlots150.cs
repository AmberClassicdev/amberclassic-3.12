using Amberline.Core;

namespace Amberline.Simulation.Combat;

/// <summary>
/// NOT RETAIL, patch 150: the attack slot of a swing, where a script chose the unit's slots (<see cref="Entity.AttackSlots150"/>); otherwise
/// <see cref="CombatRules.AttackSlot"/>. A miss or a dodge keeps the shared rule (150 plays it as the base attack). A normal swing takes the
/// script's slot at the character's animation index, wrapped over the script's list.
/// </summary>
public static class AttackSlots150
{
    // The server's numbers of the attacks and critical attacks in order (HeroAttackTimings.AttackSlotNames).
    private static readonly int[] Attacks312 = [0, 1, 2, 3, 10, 11], Crits312 = [4, 7, 8, 9, 12, 13];

    public static int Slot(Entity attacker, BasicAttackOutcome outcome, int animationIndex)
    {
        if (attacker.AttackSlots150 is not { Normal.Length: > 0 } choice)
        {
            var (attacks, crits) = attacker.AttackCycle312;
            return outcome switch
            {
                BasicAttackOutcome.Normal when attacks > 0 => Attacks312[animationIndex],
                BasicAttackOutcome.Critical when crits > 0 => Crits312[attacker.NextAttack312 % crits],
                _ => CombatRules.AttackSlot(outcome, animationIndex),
            };
        }
        return outcome switch
        {
            BasicAttackOutcome.Critical => choice.Critical,
            BasicAttackOutcome.Miss or BasicAttackOutcome.Dodge => CombatRules.AttackSlot(outcome, animationIndex),
            _ => choice.Normal[Math.Abs(animationIndex) % choice.Normal.Length],
        };
    }
}
