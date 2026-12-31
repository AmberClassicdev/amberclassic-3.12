using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Core;

namespace Amberline.Simulation.Spells.Bb;

/// <summary>
/// NOT RETAIL: natives only the scripts written for Amberline call (150/scripts). The shipped scripts carry their numbers as literals; a script
/// written for Amberline reads them from the player's own spell data at run time instead, so no number of the client's files is copied into it.
/// </summary>
internal sealed partial class BbNativeHandlers
{
    private static readonly HashSet<string> Authored150Bound = new(StringComparer.Ordinal) { "BBGetBuffAttackDamage312", "BBGetAttacksPerSecond312", "BBSetBuffCounter312", "BBSetSlotRange312", "BBMissileEffect312", "BBChangeMissileSpeed312", "BBUnitInBox312", "BBOffsetPosition312", "BBSetSpellsFree312", "BBSetResourceState312", "BBGetSpellEffect", "BBGetSpellCoefficient", "BBSetSpellAmmo312", "BBSetPassiveCooldown312", "BBForEachUnitBehind312", "BBSpellOffsetUnit312", "BBTurnLineMissile", "BBGetAttackTarget", "BBGateCrossing150", "BBIsLargeMinion", "BBIsLargeUnit", "BBGetCreepSize312", "BBPredictUnitPosition", "BBGetAttackRange150", "BBGetMapID150", "BBGetOrbitCenter150", "BBSpotSeenByTeam150", "BBEndChargeCast150", "BBLeapAttack150" };

    private bool ExecuteAuthored150(BbCall call)
    {
        switch (call.Function)
        {
            case "BBGetSpellEffect": GetSpellEffect(call); return true;
            case "BBGetBuffAttackDamage312": GetBuffAttackDamage312(call); return true;
            case "BBSetSlotRange312": SetSlotRange312(call); return true;
            case "BBGetSpellCoefficient": GetSpellCoefficient(call); return true;
            case "BBTurnLineMissile": TurnLineMissile(call); return true;
            case "BBGetAttackTarget": GetAttackTarget(call); return true;
            case "BBGateCrossing150": GateCrossing150(call); return true;
            case "BBIsLargeMinion": IsLargeMinion(call); return true;
            case "BBIsLargeUnit": IsLargeUnit(call); return true;
            case "BBGetAttacksPerSecond312": GetAttacksPerSecond312(call); return true;
            case "BBChangeMissileSpeed312": ChangeMissileSpeed312(call); return true;
            case "BBMissileEffect312": MissileEffect312(call); return true;
            case "BBUnitInBox312": UnitInBox312(call); return true;
            case "BBOffsetPosition312": OffsetPosition312(call); return true;
            case "BBSetSpellsFree312": SetSpellsFree312(call); return true;
            case "BBSetResourceState312": if (Unit(call, "TargetVar") is { } holder) Spells.Effects.SendResourceState(holder, (int)Sum(call, "State")); return true;
            case "BBGetCreepSize312": GetCreepSize312(call); return true;
            case "BBGetAttackRange150": GetAttackRange150(call); return true;
            case "BBGetMapID150": GetMapID150(call); return true;
            case "BBPredictUnitPosition": PredictUnitPosition(call); return true;
            case "BBGetOrbitCenter150": GetOrbitCenter150(call); return true;
            case "BBSpotSeenByTeam150": SpotSeenByTeam150(call); return true;
            case "BBEndChargeCast150": EndChargeCast150(call); return true;
            case "BBLeapAttack150": LeapAttack150(call); return true;
            case "BBSetBuffCounter312": SetBuffCounter312(call); return true;
            case "BBSetSpellAmmo312": SetSpellAmmo312(call); return true;
            case "BBSetPassiveCooldown312": SetPassiveCooldown312(call); return true;
            case "BBForEachUnitBehind312": ForEachUnitBehind312(call); return true;
            case "BBSpellOffsetUnit312": SpellOffsetUnit312(call); return true;
            default: return false;
        }
    }

    /// <summary>
    /// NOT RETAIL <c>BBEndChargeCast150</c> (<c>OwnerVar</c>, <c>SlotNumber</c>, <c>AimVar</c>): tells the clients that the charged cast of that champion slot
    /// ends here, aimed at <c>AimVar</c> (the cast answer flagged isEndCharge, <see cref="Network.Protocol.SpellPackets.CastSpellAnswerEndCharge"/>).
    /// Varus's Piercing Arrow (150/scripts) calls it at the release, after the arrow: Riot's 1.0.0.151 servers sent it there, and the 1.0.0.150
    /// client keeps the bow drawn and its cast bar up until it comes. The shipped scripts have no charged spell and no such block.
    /// <c>Failed = true</c>: the charge ended without a shot (the hold ran out, a stun, a silence, a taunt); Riot's servers sent the unit's stop (0x33 on the 150
    /// wire) and no such answer.
    /// </summary>
    private void EndChargeCast150(BbCall call)
    {
        var owner = Unit(call, "OwnerVar");
        if (owner is null) return;
        if (Flag(call, "Failed", false))
        {
            if (Spells.Effects.IsReferenceReady(owner)) Spells.Effects.SendStopAttack(owner);
            return;
        }
        var aim = PositionOf(PositionOperand(call, "AimVar"));
        if (aim is null || Spells.ChargedSpell(owner, (int)Sum(call, "SlotNumber")) is not { } spell) return;
        Spells.Effects.SendEndChargeCast(owner, spell, aim.Value);
    }

    /// <summary>
    /// NOT RETAIL <c>BBSetBuffCounter312</c> (<c>TargetVar</c>, <c>BuffName</c>, <c>Counter</c>): the number the counter buff (<c>BUFF_AmmoStack</c>) of that
    /// name shows on the unit (Adoration, Siphoning Strike, Phoenix Stance). Without it the icon shows the buff's stacks but one.
    /// </summary>
    private void SetBuffCounter312(BbCall call)
    {
        if (Unit(call, "TargetVar") is not { } unit || call.Value("BuffName") is not string name) return;
        if (unit.Buffs.FirstOrDefault(buff => buff.HasName(name)) is not { } counter) return;
        counter.Payload.Counter312 = (int)Sum(call, "Counter");
        Spells.Effects.SendBuffCounter(unit, counter);
    }

    /// <summary>
    /// NOT RETAIL <c>BBSetSpellAmmo312</c> (<c>OwnerVar</c>, <c>SlotNumber</c>, <c>Ammo</c>, <c>Remaining</c>, <c>Total</c>): tells the clients how many charges
    /// a champion slot holds and how long the next one takes, in seconds (0 and 0 when the slot is full). The 3.12 records name the spells that hold
    /// charges (<c>MaxAmmo</c>, <c>AmmoRechargeTime</c>); the count itself is kept by the script of the champion (150/scripts), whose <c>CanCast</c>
    /// refuses an empty slot. Vi's Excessive Force.
    /// </summary>
    private void SetSpellAmmo312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { } owner) return;
        Spells.Effects.SendSpellAmmo(owner, (int)Sum(call, "SlotNumber"), (int)Sum(call, "Ammo"), Sum(call, "Remaining"), Sum(call, "Total"));
    }

    /// <summary>
    /// NOT RETAIL <c>BBSetPassiveCooldown312</c> (<c>OwnerVar</c>, <c>Duration</c> or <c>DurationVar</c>, <c>KeepTotal</c>): starts the timer on the hero's
    /// passive icon, ready again <c>Duration</c> seconds from now (<c>mPassiveCooldownEndTime</c> and <c>mPassiveCooldownTotalTime</c>, sent to the clients
    /// at once). Riot's 3.12 server set both fields as the passive was used (Blast Shield: the end 18, 13 or 8 s after each of 84 shields of one replay,
    /// the length the same); its script call is not in the shipped files (the 3.12 scripts carry no code).
    /// <c>KeepTotal = true</c> moves the end only and keeps the length (Ki Strike's timer, shortened by Shen's attacks; an end already past is now).
    /// Otherwise a duration of 0 or less clears the timer as Riot's server did when Mana Barrier's and Cell Division's waits ran out: the end now, the
    /// length 0 (3.12 replays: 5 of 5 and 10 of 10; the 2 other Cell Divisions were still waiting when their recordings ended).
    /// </summary>
    private void SetPassiveCooldown312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } owner) return;
        var duration = Sum(call, "Duration");
        var now = Spells.CurrentTime;
        if (call.Value("KeepTotal") is true)
            owner.PassiveCooldownEndTime = now + Math.Max(0.0, duration);
        else
        {
            owner.PassiveCooldownTotalTime = duration > 0.0 ? duration : 0.0;
            owner.PassiveCooldownEndTime = now + Math.Max(0.0, duration);
        }
        Spells.Effects.SendPassiveCooldown(owner);
    }

    /// <summary>
    /// NOT RETAIL <c>BBForEachUnitBehind312</c> (<c>AttackerVar</c>, <c>CenterVar</c>, <c>FacingVar</c>, <c>Radius</c>, <c>Range</c>, <c>Angle</c> (each
    /// with its <c>Var</c>), <c>Flags</c>, <c>IteratorVar</c>, sub-blocks): runs the blocks once for every unit the flags admit (the area gate of
    /// <c>BBForEachUnitInTargetArea</c>) that stands within <c>Radius</c> of the centre unit, or in the cone that starts at the centre unit and opens
    /// toward <c>FacingVar</c> (a unit or a point), <c>Range</c> long and <c>Angle</c> degrees to each side, widened by half each unit's width (the
    /// client's cone test, <see cref="Cone.Contains"/>). Each unit once. Excessive Force (ViE): the shipped scripts have no call that places a cone
    /// on another unit than the caster.
    /// </summary>
    private void ForEachUnitBehind312(BbCall call)
    {
        var attacker = Unit(call, "AttackerVar");
        if (Unit(call, "CenterVar") is not { } centre) return;
        var facing = call.Table("FacingVarTable", create: false)[call.Value("FacingVar")] switch
        {
            Entity unit => unit.Position,
            BbTable point => BbSpellHost.Ground(point),
            _ => throw new BbRuntimeException("BBForEachUnitBehind312 has no facing point"),
        };
        var origin = centre.Position;
        var direction = new Position2(facing.X - origin.X, facing.Z - origin.Z);
        var radius = Sum(call, "Radius");
        var range = Sum(call, "Range");
        var angle = Sum(call, "Angle");
        var flags = (call.Value("Flags") as string ?? string.Empty).Split(' ', StringSplitOptions.RemoveEmptyEntries).ToHashSet();
        var iterator = call.Value("IteratorVar") ?? throw new BbRuntimeException("BBForEachUnitBehind312 has no IteratorVar");
        var picked = BbSpellTargeting.Area(Spells, attacker, origin, Math.Max(radius, range), flags, structures: true)
            .Where(unit => BbSpellTargeting.InCircle(unit, origin, radius) || Cone.Contains(Spells.Data, unit, origin, direction, range, angle))
            .ToList();
        foreach (var unit in picked)
        {
            call.Scope.Vars[iterator] = unit;
            call.ExecuteSubBlocks();
        }
    }

    /// <summary>
    /// NOT RETAIL <c>BBSpotSeenByTeam150</c> (<c>ViewerVar</c>, <c>TargetVar</c>, the output <c>Result</c>): whether the sight of the viewer's team
    /// (fog of war, brush, terrain) covers the spot the target stands on, whatever the target's stealth. Evelynn's Shadow Walk (150/scripts): a
    /// nearby enemy champion reveals her only where his team would see her unstealthed; in a bush or in fog she stays hidden (the Evelynn page of
    /// the 2012 wiki: "The red eye will not appear above the enemy champion if Evelynn is in the fog of war for the enemy"). BBCanSeeTarget
    /// answers with stealth counted, so it cannot ask that.
    /// </summary>
    private void SpotSeenByTeam150(BbCall call)
    {
        var viewer = Unit(call, "ViewerVar");
        var target = Unit(call, "TargetVar");
        StoreOut(call, "Result", viewer is not null && target is not null && Spells.TeamSeesSpot(viewer.Team, target));
    }

    /// <summary>
    /// <c>BBGetOrbitCenter150</c>: <c>PositionVar</c> = the centre of the circle of radius <c>Radius</c> (<c>RadiusVar</c>) that passes through
    /// <c>UnitVar</c>'s position and the point <c>EndVar</c>, on the side from which a circle missile with a positive
    /// <c>CircleMissileAngularVelocity</c> reaches the point along the shorter arc. A radius under half the distance is raised to it (the two
    /// points are then opposite ends of the circle). NOT RETAIL. Diana's Crescent Strike (150/scripts): DianaArc's record gives the arc's
    /// radius (480) and the building blocks have neither a square root nor an arc cosine to place its centre.
    /// </summary>
    private void GetOrbitCenter150(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        if (unit is null) return;
        var start = unit.Position;
        var end = SpawnPosition(call, "EndVar");
        var dx = end.X - start.X;
        var dz = end.Z - start.Z;
        var distance = Math.Sqrt(dx * dx + dz * dz);
        if (distance < 1e-6)
        {
            StoreOut(call, "Position", _host.Point(start));
            return;
        }
        var radius = Math.Max(Sum(call, "Radius"), distance / 2.0);
        var height = Math.Sqrt(Math.Max(0.0, radius * radius - distance * distance / 4.0));
        var middle = new Position2((start.X + end.X) / 2.0, (start.Z + end.Z) / 2.0);
        var center = new Position2(middle.X - dz / distance * height, middle.Z + dx / distance * height);
        // Counter-clockwise from the start to the end round this centre (the way a positive angular velocity turns)?
        var turn = (start.X - center.X) * (end.Z - center.Z) - (start.Z - center.Z) * (end.X - center.X);
        if (turn <= 0) center = new Position2(middle.X + dz / distance * height, middle.Z - dx / distance * height);
        StoreOut(call, "Position", _host.Point(center));
    }

    /// <summary>
    /// NOT RETAIL <c>BBGetAttacksPerSecond312</c> (<c>TargetVar</c>, <c>DestVar</c>): the hero's basic attacks per second, as its swings are timed
    /// (<see cref="Stats.HeroAttackTimings"/>). The Culling's rate of fire is Effect4 + Effect3 x this. The shipped natives have the bonus only.
    /// </summary>
    private void GetAttacksPerSecond312(BbCall call) =>
        StoreOut(call, "Dest", Unit(call, "TargetVar") is { UnitType: UnitType.Hero } hero ? 1.0 / Stats.HeroAttackTimings.For(hero, Spells.Data).Period : 0.0);

    /// <summary>
    /// NOT RETAIL <c>BBUnitInBox312</c>: <c>DestVar</c> = whether <c>TargetVar</c> touches the box centred on <c>CenterVar</c>, half length <c>HalfLength</c>
    /// along the direction from <c>FromVar</c> to <c>ToVar</c> and <c>HalfWidth</c> to each side (the test of <c>BBForEachUnitInTargetRectangle</c>, whose
    /// box can only point away from its attacker: Ardent Blaze's cross keeps the direction of a missile Lucian has walked away from).
    /// </summary>
    private void UnitInBox312(BbCall call)
    {
        if (Unit(call, "TargetVar") is not { } unit || PositionOf(PositionOperand(call, "CenterVar")) is not { } center ||
            PositionOf(PositionOperand(call, "FromVar")) is not { } from || PositionOf(PositionOperand(call, "ToVar")) is not { } to)
            throw new BbRuntimeException("BBUnitInBox312 needs TargetVar, CenterVar, FromVar and ToVar");
        double dx = to.X - from.X, dz = to.Z - from.Z;
        var length = Math.Sqrt(dx * dx + dz * dz);
        StoreOut(call, "Dest", length > 1e-6 &&
            BbSpellTargeting.InsideBox(unit, center, new Position2(dx / length, dz / length), Sum(call, "HalfWidth"), Sum(call, "HalfLength")));
    }

    /// <summary>
    /// NOT RETAIL <c>BBChangeMissileSpeed312</c>: the line missiles of <c>SpellName</c> that <c>OwnerVar</c> has in flight get <c>Speed</c> more units a second
    /// after <c>Delay</c> seconds, and the clients are told (S2C_ChangeMissileSpeed, new in 3.12). Called where the missile leaves.
    /// </summary>
    private void ChangeMissileSpeed312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { } owner || call.Value("SpellName") is not string spellName) return;
        double change = Sum(call, "Speed"), delay = Sum(call, "Delay");
        foreach (var flight in _host.Router.Missiles.Live)
        {
            if (!ReferenceEquals(flight.Caster, owner) || !string.Equals(flight.SpellName, spellName, StringComparison.OrdinalIgnoreCase)) continue;
            flight.SpeedChange = change;
            flight.SpeedChangeDelay = delay;
            Spells.Effects.SendMissileSpeedChange(flight.MissileNetId, change, delay);
        }
    }

    /// <summary>
    /// NOT RETAIL <c>BBMissileEffect312</c>: <c>EffectName</c> attached to the bone <c>BoneName</c> of the missile <c>MissileIDVar</c>, made at <c>PosVar</c>
    /// or, without one, where that line missile flies (nothing when it is gone). <c>OnTarget</c>: the missile is the target object too. <c>EffectIDVar</c>: for BBSpellEffectRemove.
    /// </summary>
    private void MissileEffect312(BbCall call)
    {
        if (call.Value("EffectName") is not string effect || call.Value("MissileIDVar") is not { } name ||
            call.Table("MissileIDVarTable", create: false)[name] is not double id || id <= 0.0) return;
        var missile = (uint)id;
        var at = PositionOf(PositionOperand(call, "PosVar")) ?? (_host.Router.Missiles.Find(missile) is { } flight ? flight.Position : (Position2?)null);
        if (at is not { } point) return;
        var onTarget = Flag(call, "OnTarget", false);
        Spells.Effects.EffectPackage = EffectPackage150();
        Spells.Effects.EffectMissileNetId = missile;
        Spells.Effects.EffectTargetAtOrigin = !onTarget;
        var made = Spells.Effects.CreateEffect(effect, point, flags: 0x0020, boneName: call.Value("BoneName") as string, fowTeam: _host.Frame.Owner?.Team);
        if (call.Value("EffectIDVar") is { } idName) call.Table("EffectIDVarTable", create: true)[idName] = (double)made;
        Spells.Effects.EffectTargetAtOrigin = false;
        Spells.Effects.EffectMissileNetId = 0;
        Spells.Effects.EffectPackage = 0;
    }

    /// <summary>
    /// NOT RETAIL <c>BBOffsetPosition312</c>: <c>PosVar</c> moved <c>Along</c> units in the direction from <c>FromVar</c> to <c>ToVar</c> and <c>Side</c>
    /// units to the right of it, into <c>ResultVar</c>. The shipped natives offset a point from a unit's facing only, and The Culling's shots keep
    /// the direction of the cast while Lucian walks and turns.
    /// </summary>
    private void OffsetPosition312(BbCall call)
    {
        if (PositionOf(PositionOperand(call, "PosVar")) is not { } at || PositionOf(PositionOperand(call, "FromVar")) is not { } from ||
            PositionOf(PositionOperand(call, "ToVar")) is not { } to) throw new BbRuntimeException("BBOffsetPosition312 needs PosVar, FromVar and ToVar");
        double dx = to.X - from.X, dz = to.Z - from.Z;
        var length = Math.Sqrt(dx * dx + dz * dz);
        if (length < 1e-6) { dx = 0.0; dz = 1.0; } else { dx /= length; dz /= length; }
        double along = Sum(call, "Along"), side = Sum(call, "Side");
        // Raise keeps the height of the point over the ground and adds to it (the sparks of The Culling, 100 under its shots); without it the result is on the ground.
        var height = call.Value("Raise") is double raise ? _host.HeightAbove(PositionOperand(call, "PosVar")) + raise : 0.0;
        StoreOut(call, "Result", _host.Point(new Position2(at.X + dx * along + dz * side, at.Z + dz * along - dx * side), height));
    }

    /// <summary>
    /// <c>BBGetAttackTarget</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = the live unit <c>UnitVar</c> is ordered to attack, else <c>Nothing</c>. Rengar's
    /// Unseen Predator (150/scripts) leaps at the target of an attack order he gives from the brush, before he is in range; the shipped scripts
    /// have no getter for that order.
    /// </summary>
    private void GetAttackTarget(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        var target = unit?.AttackTarget is { } id ? Spells.World.Get(id) : null;
        StoreOut(call, "Dest", target is { Alive: true } ? target : BbScope.NothingUnit);
    }

    /// <summary>
    /// NOT RETAIL <c>BBLeapAttack150</c> (<c>AttackerVar</c>, <c>TargetVar</c>): <c>AttackerVar</c>'s basic attack lands on <c>TargetVar</c> at once,
    /// without a windup or an attack packet (<see cref="Combat.CombatService.LeapAttack150"/>). Rengar's Unseen Predator (150/scripts) calls it
    /// where his leap lands (<c>Extra</c> true: beside the swings, the attack timer untouched, Lucian's second shot): Riot's server dealt the attack's damage there. The shipped scripts have no native that makes a unit attack.
    /// </summary>
    private void LeapAttack150(BbCall call)
    {
        if (Unit(call, "AttackerVar") is not { } attacker || Unit(call, "TargetVar") is not { } target) return;
        Spells.Combat.LeapAttack150(attacker, target, Flag(call, "Extra", false));
    }

    /// <summary>
    /// <c>BBIsLargeMinion</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = true when <c>UnitVar</c> is a lane siege or super minion, else false.
    /// Fiora's Riposte (150 tooltip: "[client text]") parries the large minions; the shipped compare
    /// operations tell a minion from a champion but not a large minion from a small one.
    /// </summary>
    /// <summary>
    /// <c>BBGetAttackRange150</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = the attack range of <c>UnitVar</c> (its base range with every bonus, the
    /// one its attacks use), 0 without a unit. NOT RETAIL. Tristana's Explosive Shot reaches as far as her attacks from 1.0.0.150 (patch notes:
    /// "Cast range now matches her attack range (including per level increases from Draw a Bead)"); GetStat has only the flat bonus of buffs.
    /// </summary>
    private void GetAttackRange150(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        call.Table("DestVarTable", create: true)[call.Value("DestVar")] = unit?.AttackRange ?? 0.0;
    }

    /// <summary>
    /// <c>BBSetSlotRange312</c>: <c>OwnerVar</c>'s champion slot <c>SlotNumber</c> is cast from <c>Range</c> plus <c>RangeVar</c> (0: from the spell's own
    /// range again). NOT RETAIL. The client learns it from ChangeSlotSpellData type 2, which is sent when the range changes; Riot's server repeated
    /// Tristana's every quarter second.
    /// </summary>
    private void SetSlotRange312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { } unit) return;
        var slot = (int)Sum(call, "SlotNumber");
        var range = Sum(call, "Range");
        if (unit.SpellSlotRanges.TryGetValue(slot, out var before) ? before == range : range <= 0.0) return;
        if (range > 0.0) unit.SpellSlotRanges[slot] = range;
        else unit.SpellSlotRanges.Remove(slot);
        if (Spells.Effects.IsReferenceReady(unit)) Spells.Effects.SendSlotRange(unit, slot, range);
    }

    /// <summary>
    /// <c>BBGetMapID150</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = the number of the map being played (1, 8 the Crystal Scar, 10 the Twisted
    /// Treeline, 12). NOT RETAIL. Most values of one map are in the spell records (<see cref="MapValues312"/>); Wukong's Stone Skin has no record.
    /// </summary>
    private void GetMapID150(BbCall call) => call.Table("DestVarTable", create: true)[call.Value("DestVar")] = (double)Spells.Data.Paths.MapId;

    /// <summary>The neutral monsters of Summoner's Rift that count as large (see <see cref="IsLargeUnit"/>).</summary>
    private static readonly HashSet<string> LargeMonsters = new(StringComparer.OrdinalIgnoreCase)
        { "AncientGolem", "LizardElder", "GiantWolf", "Wraith", "Golem", "Dragon", "Worm" };

    /// <summary>
    /// <c>BBIsLargeUnit</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = true when <c>UnitVar</c> is a champion, a siege or super minion or a large
    /// monster. NOT RETAIL. The bonus of Siphoning Strike, Baleful Strike and Enrage is doubled against them (patch notes V3.01, 3.12 tooltips).
    /// 3.12 replays, Nasus's stack counter: 6 for a champion, a siege minion and each monster of the list but Baron (not seen), 3 for the other lane
    /// minions, LesserWraith, YoungLizard, Wolf and SmallGolem. Baron is on the list by the tooltip's wording. The monsters of Twisted Treeline were
    /// not seen in any replay and count as small.
    /// </summary>
    private void IsLargeUnit(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        var large = unit is not null && (unit.UnitType == UnitType.Hero || unit.MinionType is MinionType.Siege or MinionType.Super
            || LargeMonsters.Contains(unit.Name));
        StoreOut(call, "Dest", large);
    }

    private void IsLargeMinion(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        StoreOut(call, "Dest", unit?.MinionType is MinionType.Siege or MinionType.Super);
    }

    /// <summary>The small monsters of the camps: the ones that stand beside a larger one.</summary>
    private static readonly HashSet<string> SmallMonsters312 =
        new(StringComparer.OrdinalIgnoreCase) { "YoungLizard", "wolf", "LesserWraith", "SmallGolem", "TT_NGolem2", "TT_NWolf2", "TT_NWraith2" };

    /// <summary>The larger monsters of Twisted Treeline's camps (see <see cref="GetCreepSize312"/>).</summary>
    private static readonly HashSet<string> TreelineLarge312 =
        new(StringComparer.OrdinalIgnoreCase) { "TT_NGolem", "TT_NWolf", "TT_NWraith", "TT_Spiderboss" };

    /// <summary>
    /// <c>BBSetSpellsFree312</c>: while <c>State</c> stands, the champion spells of <c>TargetVar</c> cost nothing. NOT RETAIL. Riot shows Iceborn's free cast by the
    /// zero costs of the stat block alone, without the packet of <c>BBSetPARCostInc</c>.
    /// </summary>
    private void SetSpellsFree312(BbCall call)
    {
        if (Unit(call, "TargetVar") is not { } unit) return;
        unit.SpellsAreFree312 = Flag(call, "State", false);
        if (unit.UnitType == UnitType.Hero) Spells.SendChampionStats(unit);
    }

    /// <summary>
    /// <c>BBSpellOffsetUnit312</c>: adds <c>UnitVar</c> to the units the champion slot <c>SlotNumber</c> of <c>OwnerVar</c> is also cast from
    /// (<c>State</c> true), or takes it off that list (false). NOT RETAIL. The 3.12 packet carries the whole list: Riot sent Zed's client the shadow of Living Shadow, that of
    /// Death Mark or both, and an empty list when the last one was gone.
    /// </summary>
    private void SpellOffsetUnit312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } owner || Unit(call, "UnitVar") is not { } unit) return;
        var slot = (int)Sum(call, "SlotNumber");
        if (slot is < 0 or > 3) throw new BbRuntimeException($"BBSpellOffsetUnit312: slot {slot} is not a champion slot");
        if (!owner.SpellOffsetUnits312.TryGetValue(slot, out var units)) owner.SpellOffsetUnits312[slot] = units = [];
        var state = Flag(call, "State", true);
        if (units.Contains(unit.NetId) == state) return;
        if (state) units.Add(unit.NetId);
        else units.Remove(unit.NetId);
        if (Spells.Effects.IsReferenceReady(owner)) Spells.Effects.SendSpellOffsetTargets312(owner, slot, units);
    }

    /// <summary>
    /// <c>BBGetCreepSize312</c>: <c>DestVar</c> = 2 for a siege or super minion and for a large monster, 1 for any other lane minion or monster, 0 for everything
    /// else (champions, wards, pets, structures, summoned units). NOT RETAIL. Thresh's souls: large units always leave one, small ones sometimes.
    /// </summary>
    private void GetCreepSize312(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        StoreOut(call, "Dest", unit switch
        {
            null => 0.0,
            { MinionType: MinionType.Siege or MinionType.Super } => 2.0,
            { MinionType: not null, Kind: EntityKind.Minion } => 1.0,
            // By name: the helpers of spells (TestCube, Syndra's spheres) and the health relics are Monster or Neutral too.
            _ when SmallMonsters312.Contains(unit.Name) => 1.0,
            _ when LargeMonsters.Contains(unit.Name) || TreelineLarge312.Contains(unit.Name) => 2.0,
            _ => 0.0,
        });
    }

    /// <summary>
    /// <c>BBPredictUnitPosition</c>: <c>PositionVar</c> = where <c>UnitVar</c> will be after <c>Time</c> (<c>TimeVar</c>) seconds if it keeps walking its
    /// current path at its current movement speed (the end of the path if it gets there first), and <c>MovingVar</c> = whether it has a path
    /// to walk. Draven's Spinning Axe lands "at a location determined by Draven's current movement direction and speed" (wiki, December 2012).
    /// </summary>
    private void PredictUnitPosition(BbCall call)
    {
        var unit = Unit(call, "UnitVar");
        if (unit is null) return;
        var position = unit.Position;
        var left = Math.Max(0, Sum(call, "Time")) * Math.Max(0, unit.Speed);
        var moving = false;
        foreach (var point in unit.Waypoints)
        {
            var dx = point.X - position.X;
            var dz = point.Z - position.Z;
            var length = Math.Sqrt(dx * dx + dz * dz);
            if (length < 1e-6) continue;
            moving = true;
            if (length >= left)
            {
                position = new Position2(position.X + dx / length * left, position.Z + dz / length * left);
                left = 0;
                break;
            }
            position = point;
            left -= length;
        }
        StoreOut(call, "Position", _host.Point(position));
        StoreOut(call, "Moving", moving);
    }

    /// <summary>
    /// NOT RETAIL. <c>BBGetBuffAttackDamage312</c>: <c>DestVar</c> = the flat attack damage that the buff <c>BuffName</c> gives <c>TargetVar</c> in the
    /// stats he has now (0 without the buff, or before his stats count it).
    /// </summary>
    private void GetBuffAttackDamage312(BbCall call)
    {
        var name = call.Value("BuffName") as string;
        StoreOut(call, "Dest", Unit(call, "TargetVar") is { } unit
            ? BbSpellHost.StatBuffs(unit).Where(buff => string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase)).Sum(buff => buff.Payload.AttackDamage)
            : 0.0);
    }

    /// <summary>
    /// <c>BBGetSpellEffect</c> with <c>DataField</c> (<c>CastRadius</c>, <c>CastRange</c>, <c>LineWidth</c>, <c>Coefficient</c> ...): that number of the
    /// spell's <c>SpellData</c> section instead of an effect amount (0 when absent or not a number); with <c>DataFieldByLevel = true</c>, the
    /// field of the level (<c>Cooldown3</c>) when the data has it.
    /// <para>
    /// Without <c>DataField</c>, <c>DestVar</c> (in <c>DestVarTable</c>) = <c>SpellData*Effect&lt;Effect&gt;Level&lt;level&gt;Amount</c> of the spell
    /// <c>SpellName</c> (default: the running script's), at the level <c>Level</c> (the shared number getter: <c>Level</c>, <c>LevelVar</c>), else the
    /// scope's level, else 1. A level past the spell's last rank reads the last rank; an effect the spell lacks reads 0.
    /// </para>
    /// </summary>
    private void GetSpellEffect(BbCall call)
    {
        var name = call.Value("SpellName") as string ?? _host.Frame.ScriptName;
        var effect = (int)Sum(call, "Effect");
        var level = call.Has("Level") || call.Has("LevelVar") ? (int)Sum(call, "Level") : call.Scope.Level is { } scoped ? (int)scoped : 1;
        var amount = 0.0;
        if (call.Value("DataField") is string field)
        {
            // DataFieldByLevel = true reads the field of the level first (Cooldown3, ManaCost3, CastRange3), then the plain field.
            if (Spells.Data.HasSpell(name))
            {
                var raw = Spells.Data.Spell(name).Raw;
                foreach (var key in call.Value("DataFieldByLevel") is true ? new[] { field + Math.Max(level, 1), field } : new[] { field })
                    if (raw.TryGetValue(Amberline.Data.InibinReader.KeyHash("SpellData*" + key), out var value) && value.IsNumeric)
                    {
                        amount = value.AsDouble();
                        break;
                    }
            }
        }
        else if (Spells.Data.HasSpell(name))
        {
            // Read from the raw section, not SpellData.Effects: Effects keeps ManaCost's rank count, which is 0 for a spell with no mana cost
            // (every Katarina spell), and drops an effect whose padded ranks are missing (KatarinaR's Effect1 has three). The highest rank at or
            // below the level that holds a number wins; the compiler pads unused ranks with a boolean, which is not a number. An effect that holds no number at
            // all but is true at some rank is 1 (Dark Flight's knock-up of 1 second: the compiler packs a 1 that way).
            var raw = Spells.Data.Spell(name).Raw;
            for (var rank = Math.Clamp(level, 1, 6); rank >= 1; rank--)
            {
                if (!raw.TryGetValue(Amberline.Data.InibinReader.KeyHash($"SpellData*Effect{effect}Level{rank}Amount"), out var value)) continue;
                if (value.IsNumeric) { amount = value.AsDouble(); break; }
                if (value.Kind == Amberline.Data.InibinValueKind.Boolean && value.Boolean) { amount = 1.0; continue; }
                if (value.Kind == Amberline.Data.InibinValueKind.String && Amberline.Data.InibinValue.TryAtofPrefix(value.AsString(), out var prefix))
                {
                    amount = prefix;
                    break;
                }
            }
        }
        call.Table("DestVarTable", create: true)[call.Value("DestVar")] = amount;
    }

    /// <summary>
    /// <c>BBGetSpellCoefficient</c>: <c>DestVar</c> (in <c>DestVarTable</c>) = <c>SpellData*Coefficient</c> (<c>Coefficient = 1</c>, the default) or
    /// <c>SpellData*Coefficient2</c> (<c>Coefficient = 2</c>) of the spell <c>SpellName</c> (default: the running script's); 0 for a spell with no data.
    /// </summary>
    private void GetSpellCoefficient(BbCall call)
    {
        var name = call.Value("SpellName") as string ?? _host.Frame.ScriptName;
        var which = call.Has("Coefficient") ? (int)Sum(call, "Coefficient") : 1;
        var amount = 0.0;
        if (Spells.Data.HasSpell(name))
        {
            var spell = Spells.Data.Spell(name);
            amount = which == 2 ? spell.Coefficient2 : spell.Coefficient;
        }
        call.Table("DestVarTable", create: true)[call.Value("DestVar")] = amount;
    }

    /// <summary>
    /// <c>BBTurnLineMissile</c> (<c>MissileID</c>/<c>MissileIDVar</c>, as <c>BBDestroyMissile</c>): a line missile whose spell has
    /// <c>LineMissileBounces</c> turns back toward its caster at its next step, as it does at the end of its range (the hit list is emptied).
    /// Draven's Whirling Death turns on the first champion it strikes or on the recast; the shipped scripts have no native for it (the
    /// 1.0.0.150 client's DravenR and DravenRCast carry no code). A missile that is gone, already returning or not a line is left as it is.
    /// <c>Lead</c>: a line whose spell sets <c>LineMissileUsesAccelerationForBounce</c> keeps flying that far, braking, before it turns
    /// (BbLineMissile); the clients are told the new end point (ChangeMissileTarget).
    /// </summary>
    private void TurnLineMissile(BbCall call)
    {
        // NOT RETAIL: with SpellName and OwnerVar, every live missile of that spell launched by that unit turns, whatever id a script kept. Draven's
        // recast used to read the id a BuffOnLaunchMissile stored, and that hook fires for any missile of the hero (an attack or the axe's return
        // thrown between the buff and the axes' launch), so the id could be another missile's and the recast turned nothing.
        if (call.Value("SpellName") is string spellName && Unit(call, "OwnerVar") is { } owner)
        {
            var lead = Sum(call, "Lead");
            foreach (var flight in _host.Router.Missiles.Live)
                if (ReferenceEquals(flight.Caster, owner) && string.Equals(flight.SpellName, spellName, StringComparison.OrdinalIgnoreCase))
                    flight.RequestTurn(lead);
            return;
        }
        var id = IdParam(call, "MissileID");
        if (id != 0 && _host.Router.Missiles.Find(id) is { } missile) missile.RequestTurn(Sum(call, "Lead"));
    }

    /// <summary>
    /// NOT RETAIL <c>BBGateCrossing150</c>: a gate is a segment of half length <c>HalfWidth</c> centred on <c>GateVar</c>, across the direction from
    /// <c>GateFacingVar</c> to <c>GateVar</c> (the point Jayce cast his Acceleration Gate from, so the gate stands across his aim). The path is the segment
    /// <c>FromVar</c> to <c>ToVar</c>. Writes <c>CrossedVar</c> (whether the path touches the gate), <c>CrossingVar</c> (where, when it does) and
    /// <c>DistanceVar</c> (the distance from <c>ToVar</c> to the gate segment). The shipped scripts have no vector natives; the 1.0.0.150 client ships
    /// Jayce's scripts without code, so how the retail gate met the orb is not known (the RiotZed public source intersects the two segments, as here).
    /// </summary>
    private void GateCrossing150(BbCall call)
    {
        var from = PositionOf(PositionOperand(call, "FromVar"));
        var to = PositionOf(PositionOperand(call, "ToVar"));
        var center = PositionOf(PositionOperand(call, "GateVar"));
        var facing = PositionOf(PositionOperand(call, "GateFacingVar"));
        if (from is not { } a || to is not { } b || center is not { } c || facing is not { } f)
            throw new BbRuntimeException("BBGateCrossing150 needs FromVar, ToVar, GateVar and GateFacingVar");
        var half = Sum(call, "HalfWidth");
        double dx = c.X - f.X, dz = c.Z - f.Z;
        var length = Math.Sqrt(dx * dx + dz * dz);
        if (length < 1e-6) { dx = 0.0; dz = 1.0; } else { dx /= length; dz /= length; }
        // The gate runs along the perpendicular of the aim.
        var g1 = new Position2(c.X - dz * half, c.Z + dx * half);
        var g2 = new Position2(c.X + dz * half, c.Z - dx * half);
        StoreOut(call, "Distance", SegmentDistance(b, g1, g2));
        double rx = b.X - a.X, rz = b.Z - a.Z, sx = g2.X - g1.X, sz = g2.Z - g1.Z;
        var denominator = rx * sz - rz * sx;
        var crossed = false;
        if (Math.Abs(denominator) > 1e-9)
        {
            double qx = g1.X - a.X, qz = g1.Z - a.Z;
            var t = (qx * sz - qz * sx) / denominator;
            var u = (qx * rz - qz * rx) / denominator;
            if (t is >= 0.0 and <= 1.0 && u is >= 0.0 and <= 1.0)
            {
                crossed = true;
                // At the orb's own height: the faster orb leaves from it, at twice that height (91 of them in the 3.11 to 3.13 replays: 200 above the
                // ground at the gate, 100 at the end); a crossing on the ground had it fly along the ground.
                StoreOut(call, "Crossing", _host.Point(new Position2(a.X + rx * t, a.Z + rz * t), Math.Max(0.0, _host.HeightAbove(PositionOperand(call, "ToVar")))));
            }
        }
        StoreOut(call, "Crossed", crossed);
    }

    private static double SegmentDistance(Position2 p, Position2 a, Position2 b)
    {
        double vx = b.X - a.X, vz = b.Z - a.Z;
        var squared = vx * vx + vz * vz;
        var t = squared < 1e-9 ? 0.0 : Math.Clamp(((p.X - a.X) * vx + (p.Z - a.Z) * vz) / squared, 0.0, 1.0);
        double ex = p.X - (a.X + vx * t), ez = p.Z - (a.Z + vz * t);
        return Math.Sqrt(ex * ex + ez * ez);
    }
}
