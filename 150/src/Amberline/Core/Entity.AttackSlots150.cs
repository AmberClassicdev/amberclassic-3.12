namespace Amberline.Core;

/// <summary>
/// NOT RETAIL, patch 150: the attack slots a script chose for the unit's basic attacks (BBSetAttackSlots150), in the server's attack slot
/// numbering (0 base, 1-3 ExtraAttack1-3, 4 CritAttack, 7-9 ExtraCritAttack1-3; Patch150Wire writes 7-9 as the 150 bytes 0x45-0x47;
/// 3.12 only: 10-11 ExtraAttack4-5, 12-13 ExtraCritAttack4-5, 14 ExtraAttack6).
/// Jayce's cannon plays ExtraAttack2/3 and ExtraCritAttack1 of his character data. The 1.0.0.150 client ignores SetAutocastSpellSlot -1, so
/// an auto-attack override cannot be taken back on its wire; the 0x0D slot byte needs no undo.
/// </summary>
public sealed record AttackSlotChoice150(int[] Normal, int Critical);

public sealed partial class Entity
{
    /// <summary>NOT RETAIL, patch 150: the script's attack slots, or null for the character's own choice.</summary>
    public AttackSlotChoice150? AttackSlots150 { get; set; }

    /// <summary>
    /// Patch 3.12: how many attacks the unit plays in turn instead of at random (0 for none), how many critical ones, and the next one. In the
    /// 3.12 replays Jinx goes through her six attacks in order, Lucian, Zac and Aatrox through their two; an attack cancelled in its windup is
    /// played again.
    /// </summary>
    public (int Attacks, int Crits) AttackCycle312 { get; set; }
    public int NextAttack312 { get; set; }

    /// <summary>
    /// NOT RETAIL, patch 150: the attack spell of a critical swing while a script overrides the attack (BBOverrideAutoAttack with
    /// CriticalSpellSlot), or null: the crit then swings as the override's own spell.
    /// </summary>
    public ScriptAttackOverride? CritAttackOverride150 { get; set; }

    /// <summary>
    /// Patch 150: the attack slot the current swing was sent with (<see cref="Simulation.Combat.CombatRules.AttackSlot"/>: 0-3 normal, 4
    /// critical, 5 miss, 6 dodge), or -1 for a swing sent as the cast of a script's attack override. The launch hooks read it as AttackSlot.
    /// </summary>
    public int SwingSlot150 { get; set; }
}
