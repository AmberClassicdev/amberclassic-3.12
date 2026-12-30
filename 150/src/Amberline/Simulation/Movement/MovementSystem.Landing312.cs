using Amberline.Core;
using Amberline.Data;

namespace Amberline.Simulation.Movement;

/// <summary>
/// Where the 3.12 server puts a champion whose teleport or dash asks for a point inside terrain. Measured in 3.11, 3.12 and 3.13 replays on
/// Summoner's Rift against the client's own navigation grid; the numbers are in each summary.
/// </summary>
public sealed partial class MovementSystem
{
    /// <summary>Reconstruction: below this length a dash keeps the older landing search (the back-off step is 100, nothing shorter was measured).</summary>
    internal const double DashLandingStep = 100.0;

    /// <summary>
    /// The landing of a teleport (Flash, Arcane Shift, Riftwalk, Deceive). A walkable point is the landing itself, however close to a wall. A blocked
    /// one takes the first walkable cell of a square spiral around its own cell, then the first walkable point on the way to that cell's centre, in
    /// steps of 30 from the requested point: the hero can come out on either side of the wall, farther than the range of the spell.
    /// <para>
    /// 141 Flashes into terrain: 135 landings within 35 units of this rule (the hero has already walked a step in the later packets). Arcane Shift 23
    /// of 26, Riftwalk 11 of 15, Deceive 14 of 14. The step of the original is 30 plus a small random part; this one is 30.
    /// </para>
    /// </summary>
    internal Position2 TeleportLanding(Position2 requested)
    {
        var landing = ClientAnchor(requested);
        if (_navigation.IsMovementWalkable(landing)) return landing;
        var centre = _navigation.WorldToCell(requested);
        var reach = Math.Max(_navigation.CountX, _navigation.CountY);
        foreach (var (column, row) in Spiral(reach))
        {
            var cell = new NavCell(centre.Column + column, centre.Row + row);
            if (!_navigation.IsMovementWalkable(cell)) continue;
            var middle = _navigation.CellToWorld(cell);
            var dx = middle.X - requested.X;
            var dz = middle.Z - requested.Z;
            var distance = Math.Sqrt(dx * dx + dz * dz);
            for (var travel = 30.0; travel < distance; travel += 30.0)
            {
                var point = ClientAnchor(new Position2(requested.X + dx * travel / distance, requested.Z + dz * travel / distance));
                if (_navigation.IsMovementWalkable(point)) return point;
            }
            return ClientAnchor(middle);
        }
        throw new InvalidOperationException($"No movement floor near {requested}.");
    }

    /// <summary>
    /// The point Dark Flight goes to, chosen at the cast. A walkable point is kept, whatever terrain lies between. A blocked one with floor within
    /// two cells moves there as a teleport does (<see cref="TeleportLanding"/>), on either side of the wall and past the range when it is so. One
    /// deeper in the terrain comes back along the ray, 50 at a time, to the caster's own side.
    /// <para>
    /// 3.11 replays: 501 of 503 free points kept; 14 of 17 blocked points with floor within two cells land within 5 units of this, one within 30, two
    /// 41 and 62 away (not explained). The two leaps aimed deeper ended 148 and 0 ahead, where this gives 150 and 0: that they do not cross is seen, the
    /// step of 50 only fits them.
    /// </para>
    /// </summary>
    internal Position2 LeapLanding(Position2 origin, Position2 requested)
    {
        const double step = 50.0;
        const int rings = 2;
        var centre = _navigation.WorldToCell(requested);
        if (_navigation.IsMovementWalkable(ClientAnchor(requested)) ||
            Spiral(rings).Any(cell => _navigation.IsMovementWalkable(new NavCell(centre.Column + cell.Column, centre.Row + cell.Row))))
            return TeleportLanding(requested);
        var distance = Distance(origin, requested);
        for (var travel = distance - step; travel > 0.0; travel -= step)
        {
            var point = ClientAnchor(new Position2(origin.X + (requested.X - origin.X) * travel / distance, origin.Z + (requested.Z - origin.Z) * travel / distance));
            if (_navigation.IsMovementWalkable(point)) return point;
        }
        return ClientAnchor(origin);
    }

    /// <summary>The cells around (0, 0), ring by ring, in the order the landings show: up the east side, west along the north, down the west, east along the south.</summary>
    internal static IEnumerable<(int Column, int Row)> Spiral(int rings)
    {
        for (var k = 1; k <= rings; k++)
        {
            for (var row = -k + 1; row <= k; row++) yield return (k, row);
            for (var column = k - 1; column >= -k; column--) yield return (column, k);
            for (var row = k - 1; row >= -k; row--) yield return (-k, row);
            for (var column = -k + 1; column <= k; column++) yield return (column, -k);
        }
    }

    /// <summary>
    /// The landing of a champion's own <c>FURTHEST_WITHIN_RANGE</c> dash. A walkable end is reached whatever terrain lies between. A blocked end goes
    /// back along the ray 100 units at a time, trying at each step the ray, then 50 to either side, then 100 to either side.
    /// <para>
    /// Sixteen dashes of fourteen champions: about 1 900 free ends reached in full; 73 of 96 blocked ends land within 12 units of this rule (14 of 96 for the
    /// older search). Eight of the others land 50 back on the ray, where ten more did not although it was free: not explained, so not
    /// written. Which side comes first is not known either: no measured dash had both free. Null when nothing on the way back is free.
    /// </para>
    /// <para>
    /// <paramref name="pastOrigin"/>: a dash shorter than one step takes the first step back too, which ends beyond its origin. The first move of
    /// Dark Flight, 50 back: 510 free ends reached, and with a wall there (3 of 3) it goes 50 ahead instead.
    /// </para>
    /// </summary>
    internal Position2? DashLanding(Position2 origin, Position2 requested, Entity unit, bool pastOrigin = false)
    {
        if (IsLandingFloor(requested, unit)) return ClientAnchor(requested);
        var dx = requested.X - origin.X;
        var dz = requested.Z - origin.Z;
        var distance = Math.Sqrt(dx * dx + dz * dz);
        dx /= distance;
        dz /= distance;
        for (var travel = distance - DashLandingStep; travel > (pastOrigin ? -DashLandingStep : 0.0); travel -= DashLandingStep)
            foreach (var side in (ReadOnlySpan<double>)[0.0, 50.0, -50.0, 100.0, -100.0])
            {
                var point = new Position2(origin.X + dx * travel - dz * side, origin.Z + dz * travel + dx * side);
                if (IsLandingFloor(point, unit)) return ClientAnchor(point);
            }
        return null;
    }

    /// <summary>
    /// The end of one strike of Riven's Broken Wings, asked for 15 units short of the script's point, 240 ahead at most.
    /// <para>
    /// First and second strikes: they stop before the first wall on their way (V3.10a: "only the third cast can now leap over walls"). Nine such
    /// strikes end 0 to 15 units from it, so the search steps by 15.
    /// </para>
    /// <para>
    /// Third strike (<paramref name="leap"/>): when the points 225 and 240 ahead are both blocked, it goes to the first free point beyond, looked for
    /// every 20 units, plus 100, less the script's 15. The 13 crossings of the replays, 343 to 506 units long over walls that end 256 to 419 units
    /// ahead, land within 6 units of it. One wall that still stood at 440 was not crossed: the strike then stops before it, 15 units shorter than
    /// the other two do.
    /// </para>
    /// <para>
    /// The 1.0.0.132 script sent her 75 units back from a wall that covers the points 75 and 125 ahead. The 3.12 strikes in front of such walls all
    /// go forward, so a point behind her is replaced by the full strike.
    /// </para>
    /// </summary>
    internal Position2 BrokenWingsLanding(Position2 origin, Position2 facing, Position2 requested, Entity unit, bool leap)
    {
        const double reach = 240.0;
        const double back = 15.0;
        Position2 Ahead(double travel) => new(origin.X + facing.X * travel, origin.Z + facing.Z * travel);
        if ((requested.X - origin.X) * facing.X + (requested.Z - origin.Z) * facing.Z < 0.0) requested = Ahead(reach - back);
        if (leap && !IsLandingFloor(requested, unit) && !IsLandingFloor(Ahead(reach), unit))
            for (var travel = reach + 20.0; travel <= reach + 200.0; travel += 20.0)
            {
                if (!IsLandingFloor(Ahead(travel), unit)) continue;
                var landing = Ahead(travel + 100.0 - back);
                return ClientAnchor(IsLandingFloor(landing, unit) ? landing : Ahead(travel));
            }
        if (leap && IsLandingFloor(requested, unit)) return requested;
        var distance = Distance(origin, requested);
        for (var travel = 5.0; travel <= distance; travel += 5.0)
        {
            var point = new Position2(origin.X + (requested.X - origin.X) * travel / distance, origin.Z + (requested.Z - origin.Z) * travel / distance);
            if (IsLandingFloor(point, unit)) continue;
            var stop = Math.Max(0.0, Math.Floor((travel - 5.0) / back) * back - (leap ? back : 0.0));
            return ClientAnchor(new Position2(origin.X + (requested.X - origin.X) * stop / distance, origin.Z + (requested.Z - origin.Z) * stop / distance));
        }
        return requested;
    }
}
