using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Simulation.BehaviorTrees;

/// <summary>
/// Batch 471: Dominion's capture point quests. Reconstruction: no shipped tree or script issues them. The shipped ActivateQuest and
/// TestQuestClicked nodes stand only in SpawnManagerTest (OdinScriptBehaviorTrees.xml:3404-3742), a developer's wave-spawn panel that
/// OdinScript.xml never starts, and nothing creates the quest encounters. So the server's quest driver did not ship; it is rebuilt here
/// from the wiki's rules (Dominion, Quest: "A quest is issued to both teams after the 5 minute mark. This involves capturing an
/// enemy-held point and defending a capture point you control. Completing these quests will end the quest set, sap 20 enemy Nexus
/// health, and bestow a buff 'Mark of the Conqueror'"; "A new quest is issued 5 minutes after the completion of the first.") and the
/// shipped pieces: the client's quest packet (<see cref="DominionPackets.QuestUpdate"/>), the tracker keys (fontconfig_en_US.txt:5106-5115,
/// game_quest_capture_a..e and game_quest_defend_a..e), the quest announcement (<see cref="CombatPackets.QuestReceived"/>), the point
/// markers (LEVELS/Map8/Encounters/OdinQuestIcon.json, minimap icon Quest, and OdinQuestIcon_Chaos.json, Quest_Chaos: an
/// OdinQuestIndicator whose CharOnActivate marks the guardian within 300 with OdinQuestIndicator, cleared by OdinQuestParticleRemover when
/// the marker dies) and the reward (OdinQuestBuffGiver.json: an OdinQuestBuff unit whose CharOnActivate gives every allied champion
/// OdinQuestBuff for 50 s, x1.15 / x1.3 with the mastery's MonsterBuffs / MonsterBuffs2, marks the guardians within 300 with
/// OdinQuestBuffParticle and then kills itself).
/// </summary>
public sealed partial class BehaviorTreeQuestHost
{
    /// <summary>The first set (wiki: "after the 5 minute mark") and the wait after a completion (wiki: "5 minutes after").</summary>
    public const double FirstQuestAt = 300.0;
    public const double QuestRenewal = 300.0;

    /// <summary>Wiki: a completed quest saps 20 enemy nexus health.</summary>
    public const double QuestNexusSap = 20.0;

    /// <summary>The match's random source for the quest points; null takes the lowest candidate (a check's harness).</summary>
    public IRandomSource? Random { get; init; }

    /// <summary>One team's half of a quest set: the point it must capture, the point it defends, its two quest ids and its marker.</summary>
    private sealed record QuestSide(Team Team, int Target, int Defend, uint CaptureQuest, uint DefendQuest, Entity? Marker);

    private QuestSide[]? _questSet;
    private double _nextQuestAt = FirstQuestAt;
    private uint _nextQuestId = 1;

    private void ServeQuests(double now)
    {
        if (_questSet is { } open)
        {
            EndQuestsOnCapture(open, now);
            return;
        }
        if (now < _nextQuestAt || _captures.Count != CapturePointNames.Length) return;
        // 3.11 replays (five Crystal Scar games, six sets): the two targets are always the two ends of one of the two lanes in QuestLanes, Order
        // at its first point and Chaos at the other. Checked every 10.1 s until a set goes out (sets at 300, 351 and 361 s, and 350.5 s after a
        // completion). Reconstruction: the lane is drawn from those that are open. In one game no set came after the first completion although
        // a lane was open several times; what stopped it is not known.
        _nextQuestAt = now + QuestCheckSeconds;
        var owners = CapturePointOwners;
        var lane = QuestLanes.Where(pair => owners.GetValueOrDefault(pair.Order) == Team.Order && owners.GetValueOrDefault(pair.Chaos) == Team.Chaos)
            .ToArray() is { Length: > 0 } lanes ? lanes[Random is { } random ? random.NextIndex(lanes.Length) : 0] : default;
        if (lane.Order == 0) return;
        _questSet = [
            IssueQuests(Team.Order, lane.Chaos, lane.Order, _nextQuestId, _nextQuestId + 2),
            IssueQuests(Team.Chaos, lane.Order, lane.Chaos, _nextQuestId + 1, _nextQuestId + 3),
        ];
        _nextQuestId += 4;
        // One announcement for everyone, sent by Order's fountain turret whatever the lane (six quest sets in five 3.11 replays).
        Context.Capture?.Send?.Invoke(CombatPackets.OnTeamEvent(CombatPackets.QuestReceived, BehaviorLeaves.TeamSpeaker(Context, Team.Order)));
    }

    private const double QuestCheckSeconds = 10.1;

    /// <summary>The lanes a quest set is given on (points 1 to 5, A to E): A and E, C and D.</summary>
    private static readonly (int Order, int Chaos)[] QuestLanes = [(1, 5), (3, 4)];

    /// <summary>
    /// The team gets its capture quest and its defend quest in its tracker, both primary in the 3.11 replays; its target is marked. They go to the team's
    /// clients only, with no tooltip, no reward text and no rollover handling. The quest ids count up from 1 in the replays' order: the two
    /// capture quests (Order, Chaos), then the two defend quests.
    /// </summary>
    private QuestSide IssueQuests(Team team, int target, int defend, uint captureQuest, uint defendQuest)
    {
        var side = new QuestSide(team, target, defend, captureQuest, defendQuest, null);
        foreach (var add in QuestAdds(side)) SendTeam(team, add);
        // The target is pinged on the team's map (3.11 replays: flags 0x90, sound and voice, no chat line; the source is the team's fountain turret).
        if (_captures[target - 1].Variable("CapturePosition") is Position3 at)
            SendTeam(team, PingPackets.MapPingNotification(BehaviorLeaves.TeamSpeaker(Context, team), at, 0u, MapPingCategory.Offense, showChat: false));
        return side with { Marker = SpawnAtPoint(team == Team.Order ? "OdinQuestIcon" : "OdinQuestIcon_Chaos", target, team) };
    }

    /// <summary>The tracker adds of a team's quests: its capture quest and its defend quest.</summary>
    private static PlaintextPacket[] QuestAdds(QuestSide side) =>
    [
        DominionPackets.QuestUpdate(side.CaptureQuest, DominionPackets.PrimaryQuest, DominionPackets.QuestAdd, false,
            "game_quest_capture_" + PointLetter(side.Target)),
        DominionPackets.QuestUpdate(side.DefendQuest, DominionPackets.PrimaryQuest, DominionPackets.QuestAdd, false,
            "game_quest_defend_" + PointLetter(side.Defend)),
    ];

    /// <summary>
    /// The set ends when a team holds its target. The winner's capture quest completes (flag 1) and its defend quest is hidden; the other
    /// team's two fail (flag 0: Quests.ini FailedText and FailedSound). Five ends in the 3.11 replays; the hide's flag is 1 in four of them. Both markers die,
    /// the reward giver spawns on the captured point for the winner, the other nexus loses <see cref="QuestNexusSap"/>, and the next set
    /// is due <see cref="QuestRenewal"/> seconds later.
    /// </summary>
    private void EndQuestsOnCapture(QuestSide[] set, double now)
    {
        var owners = CapturePointOwners;
        if (set.FirstOrDefault(side => owners.GetValueOrDefault(side.Target) == side.Team) is not { } winner) return;
        foreach (var side in set)
        {
            var won = side.Team == winner.Team;
            SendTeam(side.Team, DominionPackets.QuestUpdate(side.CaptureQuest, DominionPackets.PrimaryQuest, DominionPackets.QuestComplete, won));
            SendTeam(side.Team, DominionPackets.QuestUpdate(side.DefendQuest, DominionPackets.PrimaryQuest,
                won ? DominionPackets.QuestHide : DominionPackets.QuestComplete, won));
            if (side.Marker is { Alive: true } marker)
            {
                if (Context.Capture?.Kill is { } kill) kill(marker, 0u);
                else Context.Note("quest-kill", "this context has no kill hook: the quest marker stays");
            }
        }
        SpawnAtPoint("OdinQuestBuffGiver", winner.Target, winner.Team);
        // Batch 518 (Reconstruction): the winner's champions each count the team objective and get Quest Complete's score.
        PlayerScore.OnQuestComplete(winner.Team);
        // Batch 505: no floor (forum post, 15 February 2012: "completing a quest gives -20 health regardless of current health (Can win the
        // game)"), so a sap at 20 or less ends the match through the damage path.
        Score?.DamageNexus(winner.Team == Team.Order ? Team.Chaos : Team.Order, QuestNexusSap);
        _questSet = null;
        _nextQuestAt = now + QuestRenewal;
    }

    private static char PointLetter(int point) => (char)('a' + point - 1);

    private void SendTeam(Team team, PlaintextPacket packet)
    {
        if (Context.Capture?.SendTeam is { } send) send(team, packet);
        else Context.Note("quest-send", "this context has no team sender: the quest packets are not sent");
    }

    /// <summary>One unit of a shipped encounter on a capture point (its CapturePosition), for a team; null when it does not spawn.</summary>
    private Entity? SpawnAtPoint(string definition, int point, Team team)
    {
        if (Context.Encounters is not { } encounters || _captures[point - 1].Variable("CapturePosition") is not Position3 at) return null;
        if (encounters.CreateEncounter(definition, 1, "") is not { } encounter)
        {
            Context.Note("quest:" + definition, $"no encounter definition named {definition}");
            return null;
        }
        var squad = encounters.SpawnSquad(encounter, new Position2(at.X, at.Z), team, "");
        encounters.DeleteEncounter(encounter);
        return squad is { } id ? encounters.Squad(id)?.Units.FirstOrDefault() : null;
    }
}
