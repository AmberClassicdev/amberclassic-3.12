using Amberline.Core;
using Amberline.Network.Replication;

namespace Amberline.Simulation.Bots.Brains;

/// <summary>
/// NOT RETAIL (server time, 22 December 2026). A team's sight asked about many units of one unchanged world, for the bots: the answers are
/// <see cref="VisibilityRules.RevealsEntity"/>'s own. A provider too far to reach the unit is left out before the full test, which drops
/// it for the same reason.
/// </summary>
internal sealed class TeamSightNow(WorldState world, IVisionEnvironment environment)
{
    private readonly List<VisionProvider> _near = new();

    /// <summary>The test for one team, good while the world does not change.</summary>
    public Func<Entity, bool> Of(Team team, IReadOnlyList<VisionProvider> providers, Func<Position2, bool> revealsStealth) => unit =>
        unit.Team == team || VisibilityRules.RevealsEntity(world, team, environment, Near(providers, unit.Position), revealsStealth, unit);

    private List<VisionProvider> Near(IReadOnlyList<VisionProvider> providers, Position2 at)
    {
        VisibilityRules.ProvidersInReach(providers, at, _near);
        return _near;
    }
}
