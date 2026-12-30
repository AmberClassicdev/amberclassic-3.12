using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation.Buffs;

namespace Amberline.Simulation.Spells;

/// <summary>
/// The stock owner callback of the can-use check (the owner's can-use callback), for one
/// spell of one unit. A spell without <c>SpellData*CanCastWhileDisabled</c> is disabled while the caster is suppressed, cannot cast
/// (stunned, silenced, feared, asleep, in Zhonya's stasis), is feared, asleep or taunted (unless the spell carries
/// SPELL_AffectUseable, 0x8000000); <c>CantCastWhileRooted</c> spells need a unit that can move; a suppressed caster is disabled
/// unless <c>CannotBeSuppressed</c>. A root or net alone (CanMove only) never blocks an ordinary spell. The CharacterState bits come
/// from the shipped control scripts: Stun and Suppression SetStunned, Silence SetSilenced, Fear SetFeared plus CanCast off, Taunt
/// SetTaunted, Sleep SetSleep, Root SetRooted, Net SetNetted (<see cref="CharacterState"/> holds the rule, shared with the attack
/// gate and the pets). Shared by item uses and champion casts (death is a separate gate: <c>IsDisabledWhileDead</c>,
/// <c>CanOnlyCastWhileDead</c>).
/// </summary>
internal static class SpellOwnerGate
{
    /// <summary>SPELL_AffectUseable (SpellData*Flags bit 0x8000000): a taunted caster may still use it.</summary>
    private const long AffectUseable = 0x8000000;

    /// <summary>
    /// Whether <paramref name="spell"/> (null: no spell record, every flag takes the client default false) may be used by
    /// <paramref name="hero"/> in its present control state. 3.12: a dash is not a root by itself (HeroStatsService.Snapshot).
    /// </summary>
    public static bool CanUse(Entity hero, SpellData? spell)
    {
        // Stasis (ZhonyasRingShield SetStunned), Guardian Angel's revival and ActionDisabled payloads are inside the rule.
        var state = CharacterState.Of(hero);
        bool suppressed = state.Suppressed, cannotMove = !state.CanMove;
        if (ControlBlocks(state, spell)) return false;
        if (cannotMove && spell is not null && spell.RawFlag("SpellData*CantCastWhileRooted")) return false;
        if (suppressed && (spell is null || !spell.RawFlag("SpellData*CannotBeSuppressed"))) return false;
        return true;
    }

    /// <summary>1.0.0.150: the part of the rule that a control effect's end lifts (a root's CantCastWhileRooted is not in it).</summary>
    public static bool ControlBlocks(Entity hero, SpellData? spell = null) => ControlBlocks(CharacterState.Of(hero), spell);

    private static bool ControlBlocks(CharacterState state, SpellData? spell)
    {
        if (spell is not null && spell.RawFlag("SpellData*CanCastWhileDisabled")) return false;
        var affectUseable = spell is not null &&
            spell.Raw.TryGetValue(InibinReader.KeyHash("SpellData*Flags"), out var flags) &&
            flags.IsNumeric && ((long)flags.AsDouble() & AffectUseable) != 0;
        return state.Suppressed || !state.CanCast || state.Feared || state.Asleep || state.Taunted && !affectUseable;
    }

    // 1.0.0.150 copy: the 132 line refused every spell in Zhonya's stasis (NOT RETAIL, owner, 26 October 2026, "Block in stasis"). The 150
    // keeps the shipped rule (owner decision of 19 December 2026: everything that is not 150 goes): the stasis's SetStunned lets a
    // CanCastWhileDisabled spell through, and Zhonya's script seals only the summoner slots.
}
