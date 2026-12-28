using Amberline.Core;
using Amberline.Scripting.BuildingBlocks.Runtime;

namespace Amberline.Simulation.Spells.Bb;

/// <summary>
/// Mastery 724, Artificer (3.12): "[client text]". 3.12 replays: the cooldown an item's script sets is
/// x 0.925 per point (60 s gives 51, 120 s gives 102), without the champion's cooldown reduction; the cooldown the cast answer announces, the
/// wards and the potions do not change.
/// </summary>
internal static class MasteryItemCooldown
{
    /// <summary>The cooldown of an activated item, in seconds, with the share <c>Talents/724</c> writes in <c>AvatarVars</c>.</summary>
    public static double Active(BbSpellHost host, Entity hero, double seconds) =>
        hero.UnitType == UnitType.Hero &&
        BbRuntime.NumberOrNull(host.Spells.LoadoutHooks?.AvatarVars(hero)?["MasteryArtificerAmt"]) is { } share
            ? seconds * (1.0 - share) : seconds;
}
