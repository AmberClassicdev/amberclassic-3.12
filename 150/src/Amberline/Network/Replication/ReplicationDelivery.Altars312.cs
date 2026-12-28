using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Network.Replication;

public sealed partial class ReplicationDelivery
{
    /// <summary>
    /// 3.12: puts in the world the units every client must create first (Twisted Treeline's altars); null on the other maps. Called at the start of
    /// each flush that has a ready client, so before the first one sends a unit.
    /// </summary>
    public Action? CreateFirstUnits312 { get; set; }

    /// <summary>
    /// 3.12: Twisted Treeline's two altars are the first minions every client creates, seen or not. The first minion a client creates orders its one
    /// table of minion fields, and Patch312Wire writes that map's blocks for the altars' order. A client that came back got the jungle camps first
    /// (they are known before their first sight) and then read each minion's health and resource in the wrong fields: the asserts of Mana.cpp.
    /// </summary>
    private void CreateAltarsFirst312(ReplicationObserver observer, TeamVisibilityState teamState)
    {
        foreach (var altar in World.Entities.Values)
        {
            if (!altar.Alive || !Patch312Wire.IsAltar(altar.ChampionName) || observer.View.Known.Contains(altar.NetId)) continue;
            SendFreshReplication(observer, Services.BuildEntityCreation(altar, observer));
            observer.View.Known.Add(altar.NetId);
            if (!teamState.Raw.Contains(altar.NetId)) SendAll(observer, Services.BuildLeave(altar, observer));
        }
    }
}
