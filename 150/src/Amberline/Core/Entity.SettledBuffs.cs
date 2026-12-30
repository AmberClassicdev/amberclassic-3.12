using Amberline.Core.Buffs;

namespace Amberline.Core;

/// <summary>A hero's buff as his last pass found it: the live buff, and a copy with the stats it had then.</summary>
internal sealed class SettledBuff(BuffState live)
{
    private readonly BuffPayload _source = live.Payload;

    public BuffState Live { get; } = live;
    public BuffState Settled { get; } = new(live.Name, live.Payload.Clone(), live.Type, stacks: live.Stacks);

    /// <summary>Whether the live buff still gives what the copy gives: a stats hook replaces the payload, and only the slows change in place.</summary>
    public bool SameStats(BuffState buff) => ReferenceEquals(buff.Payload, _source) && buff.Stacks == Settled.Stacks &&
        buff.Payload.MoveSpeedMult == Settled.Payload.MoveSpeedMult && buff.Payload.AttackSpeedMult == Settled.Payload.AttackSpeedMult;
}

public sealed partial class Entity
{
    /// <summary>
    /// A hero's buffs as his last 0.25 s pass found them (<c>HeroStatsService.SettleStats</c>). His stats count these until the next pass. Null
    /// before his first pass, and for every other unit.
    /// </summary>
    internal IReadOnlyList<SettledBuff>? SettledBuffs { get; set; }
}
