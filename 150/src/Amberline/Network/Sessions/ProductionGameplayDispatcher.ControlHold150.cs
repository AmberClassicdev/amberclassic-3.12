using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Simulation.Buffs;
using Amberline.Simulation.Spells;

namespace Amberline.Network.Sessions;

/// <summary>
/// 1.0.0.150: what a player presses while a control effect holds the hero is kept and carried out when the effect ends.
/// <para>
/// Evidence, Riot's replays (101 spectator files of the patches 144 to 154, two of them 1.0.0.150, and player files whose ENet
/// acknowledgements date the client's commands). After a stun, charm, taunt, fear or silence the first champion spell comes 20 to 30 ms after
/// the end of the buff (one server frame) far more often than at any later moment, and in the player files the last command had reached the
/// server 74 to 167 ms before it, during the effect. The first walk or attack comes 57 ms after the end (two frames) in the same way, also
/// after a root and Zhonya's stasis, to a new destination (stun 69 times, charm 22, root 16, stasis 3) with no command after the end.
/// The two do not replace each other: of 73 instant spells cast at the end of an effect and followed by a route within 0.4 s, 25 had it
/// 40 to 60 ms after the end.
/// </para>
/// <para>
/// 3.12, Flash (the one summoner spell of the pool, Teleport and Garrison apart, whose CanCastWhileDisabled is 0): Riot's 3.11 to 3.13 replays
/// (146 files, matches recorded twice counted once) keep it too. After the last control effect that blocks it, 80 Flashes come in the first
/// server frame (17 to 37 ms) and 26, 34, 22, 23, 15 in the five next ones; Ignite, Exhaust, Barrier, Ghost and Heal, which no such effect
/// blocks, have no such peak (16, then 12, 16, 14, 12, 11). By effect, first frame against the mean of the five next: stun 33 to 10, silence 8
/// to 1, root 14 to 5, knock-up 12 to 3, fear 4 to 0.4, taunt 3 to 1 (of 10), charm and suppression 1 each (of 9 and 4), knock-back 4 to 3 (not
/// shown by itself). A root counts for Flash, which it blocks, and not for a champion spell, which it does not.
/// </para>
/// <para>
/// 3.12, items, same files and count (a root alone blocks none of them): Zhonya's Hourglass (and Wooglet's Witchcap, the same spell) is used 11
/// times in the first frame and 1, 0, 1, 3, 3 times in the five next ones, Tiamat and Ravenous Hydra 9 times and 1, 3, 3, 0, 0. The other
/// items are too few or show no clear peak, so they are not kept: Locket of the Iron Solari 4 then 1, 1, 0, 0, 2, Blade of the Ruined King 4
/// then 2, 2, 3, 1, 2, Health Potion 13 then 7, 6, 12, 5, 6, every other active 6 then 3, 5, 4, 3, 2.
/// </para>
/// <para>
/// Not shown by the replays, so left as it was: another summoner spell or another item pressed under control, Flash pressed in the hero's own dash,
/// a spell pressed in a stasis, a spell that only a root blocks (CantCastWhileRooted), a spell on cooldown, sealed or without mana. Left out
/// too: a charged spell (Varus's Piercing Arrow), whose release may come before the effect ends. Reconstruction: of several clicks the last one
/// counts, and of several spells each instant one and the last normal one, as behind another spell's windup; the replays do not show the
/// content of a command.
/// AMBERLINE_HOLD_CONTROL=0 in the server's environment drops these orders again, as before.
/// </para>
/// </summary>
internal sealed partial class ProductionGameplayDispatcher
{
    private static readonly bool HoldControl = Environment.GetEnvironmentVariable("AMBERLINE_HOLD_CONTROL") != "0";

    // Steps from the one that ends the effect (its own flush carries the buff's removal) to the one that carries out what was kept.
    private const int CastStepsAfterControl = 1, ClickStepsAfterControl = 2;

    /// <summary>What one hero was told under control: the last click, and the spells in the order of the presses.</summary>
    private sealed class ControlHeld(Entity hero)
    {
        public readonly Entity Hero = hero;
        public SessionGameplayContext? Click;
        public readonly List<(int Slot, bool Instant, SessionGameplayContext Press)> Casts = new();
        public int ClickSteps, CastSteps, FlashSteps;
    }

    private readonly Dictionary<uint, ControlHeld> _heldBehindControl = new();
    private bool _castingControlHeld;

    private ControlHeld HeldBehindControl(Entity hero)
    {
        if (!_heldBehindControl.TryGetValue(hero.NetId, out var held) || held.Hero != hero)
            _heldBehindControl[hero.NetId] = held = new ControlHeld(hero);
        return held;
    }

    /// <summary>Keeps a click the hero cannot follow now; it replaces the one kept before, here or behind a windup or a dash.</summary>
    private void HoldClickBehindControl(SessionGameplayContext context)
    {
        if (!HoldControl) return;
        if (_windupQueued.TryGetValue(context.Hero.NetId, out var older) && older.Payload.Span[0] == 0x76) ReleaseHeld(context.Hero);
        var held = HeldBehindControl(context.Hero);
        held.Click = context with { Payload = context.Payload.ToArray() };
        held.ClickSteps = 0;
        context.Hero.CastPostponedOrder = null;
        context.Hero.HeldPlayerOrder = true;
    }

    /// <summary>
    /// The key of a press in <see cref="ControlHeld.Casts"/>: the champion slot, a negative number for a summoner slot, <see cref="ItemKeys"/>
    /// and the item's id for an item, whose slot can hold another one when the effect ends.
    /// </summary>
    private static int HeldKey(SpellCastRequest request) => request.IsSummoner ? -1 - request.Slot : request.Slot;

    private const int ItemKeys = 100;

    /// <summary>Keeps an item of <see cref="ItemService.WaitsForControlEnd"/>. False: the press is not one of those.</summary>
    private bool HoldItemBehindControl(SessionGameplayContext context, SpellCastRequest request)
    {
        if (!HoldControl || request.IsSummoner || !_items.WaitsForControlEnd(context.Hero, request.Slot)) return false;
        var key = ItemKeys + context.Hero.Inventory[request.Slot - SpellSystem.ChampionSlotCount]!.ItemId;
        var held = HeldBehindControl(context.Hero);
        held.Casts.RemoveAll(press => press.Slot == key);
        held.Casts.Add((key, true, context with { Payload = context.Payload.ToArray() }));
        held.CastSteps = 0;
        return true;
    }

    /// <summary>Whether a kept press still means what it meant: an item is still in the slot that was pressed.</summary>
    private static bool StillThere(Entity hero, int key, SessionGameplayContext press) => key < ItemKeys ||
        SpellSystem.ParseCastRequest(press.Payload.Span) is { } request &&
        hero.Inventory[request.Slot - SpellSystem.ChampionSlotCount]?.ItemId == key - ItemKeys;

    /// <summary>A newer use of the item was carried out in the step between the end of the effect and the kept press.</summary>
    private void DropItemBehindControl(Entity hero, int itemId)
    {
        if (!_castingControlHeld && _heldBehindControl.TryGetValue(hero.NetId, out var held))
            held.Casts.RemoveAll(press => press.Slot == ItemKeys + itemId);
    }

    /// <summary>Keeps a champion spell or Flash that nothing but the hero's control state refuses. False: the press is not one of those.</summary>
    private bool HoldCastBehindControl(SessionGameplayContext context, SpellCastRequest request, bool normal)
    {
        if (!HoldControl || !(request.IsSummoner
                ? _spells.FlashWaitsForControlEnd(context.Hero, request.Slot)
                : _spells.WaitsForControlEnd(context.Hero, request.Slot, _spells.CurrentTime))) return false;
        var key = HeldKey(request);
        var held = HeldBehindControl(context.Hero);
        held.Casts.RemoveAll(press => press.Slot == key || normal && !press.Instant);
        held.Casts.Add((key, !normal, context with { Payload = context.Payload.ToArray() }));
        if (request.IsSummoner) held.FlashSteps = 0;
        else held.CastSteps = 0;
        return true;
    }

    /// <summary>A newer click, or a use of an object, was carried out.</summary>
    private void DropClickBehindControl(Entity hero)
    {
        if (_heldBehindControl.TryGetValue(hero.NetId, out var held)) held.Click = null;
        hero.HeldPlayerOrder = false;
    }

    /// <summary>A newer spell was cast in the step between the end of the effect and the kept press.</summary>
    private void DropCastsBehindControl(Entity hero, SpellCastRequest request, bool normal)
    {
        if (!_castingControlHeld && _heldBehindControl.TryGetValue(hero.NetId, out var held))
            held.Casts.RemoveAll(press => press.Slot == HeldKey(request) || normal && !press.Instant);
    }

    /// <summary>
    /// Runs once at the end of each step: the spells first, then the click, each through <see cref="Dispatch"/> again, which checks it like a
    /// fresh order (a click after a spell with a windup waits for its cast frame there). A hero that died loses them.
    /// </summary>
    private void ApplyHeldBehindControl()
    {
        if (_heldBehindControl.Count == 0) return;
        foreach (var (netId, held) in _heldBehindControl.ToArray())
        {
            var hero = held.Hero;
            if (!hero.Alive || _world.Get(netId) != hero)
            {
                _heldBehindControl.Remove(netId);
                if (held.Click is not null) hero.HeldPlayerOrder = false;
                continue;
            }
            held.CastSteps = SpellOwnerGate.ControlBlocks(hero) ? 0 : held.CastSteps + 1;
            held.FlashSteps = _spells.FlashBlockedByControl(hero) ? 0 : held.FlashSteps + 1;
            held.ClickSteps = ControlBlocksClicks(hero) || IsRooted(hero) ? 0 : held.ClickSteps + 1;
            var casts = held.Casts.Where(press => (press.Slot < 0 ? held.FlashSteps : held.CastSteps) > CastStepsAfterControl).ToArray();
            if (casts.Length > 0)
            {
                held.Casts.RemoveAll(press => casts.Contains(press));
                _castingControlHeld = true;
                try { foreach (var (key, _, press) in casts)
                        if (StillThere(hero, key, press)) Dispatch(press); }
                finally { _castingControlHeld = false; }
            }
            if (held.Click is { } click && held.ClickSteps > ClickStepsAfterControl)
            {
                DropClickBehindControl(hero);
                // An enemy that went out of sight meanwhile: the client would not send this attack now, and it would give the unit's place away.
                if (click.Payload.Span[5] != 3 || click.Target is not { } target || !WorldState.IsEnemy(hero, target) || _heroOrderVisible(hero, target))
                    Dispatch(click);
            }
            if (held.Click is null && held.Casts.Count == 0) _heldBehindControl.Remove(netId);
        }
    }

    private static bool ControlBlocksClicks(Entity hero) => hero.ForcedMove is not null || IsActionLocked(hero) || AiControlled(hero);

    /// <summary>Taunt, fear and flee: Hero.luaobj's OnOrder answers no order in these states (AI_TAUNTED, AI_FEARED, AI_FLEEING).</summary>
    private static bool AiControlled(Entity hero)
    {
        var state = CharacterState.Of(hero);
        return state.Taunted || state.Feared || hero.AnyBuffOrStatus(buff => buff.Type == BuffType.Flee);
    }
}
