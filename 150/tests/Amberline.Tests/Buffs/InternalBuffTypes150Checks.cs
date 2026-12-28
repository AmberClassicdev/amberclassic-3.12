using Amberline.Scripting.BuildingBlocks;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// 1.0.0.150: a BUFF_Internal buff never reaches the client (ProtocolSpellEffectSink.ReachesClient; no type-0 BuffAdd2 among the 276 385 of
/// Riot's 1.0.0.150/151 replays). Where a 1.0.0.132 script adds as BUFF_Internal a buff that Riot's server sent with a type, the patch files
/// of 150/scripts/Patches give the adds Riot's type, so the buff still reaches the client.
/// </summary>
public static class InternalBuffTypes150Checks
{
    private static readonly (string Script, string Buff, int Adds)[] Rows =
    [
        ("TeemoMoveQuickPassive", "TeemoMoveQuickDebuff", 3),
        ("LuxLightstrikeKugel", "LuxLightstrikeKugel", 1),
    ];

    // 3.12: buffs that the 3.11 and 3.12 replays never show added although their holders are there (Malphite's shield breaks 132 times, LeBlanc has
    // 63 images, Mercury's Treads are bought), or list with type 0 in the state a recording starts from (Miss Fortune, Shen).
    private static readonly (string Script, string Buff, int Adds)[] Internal312 =
    [
        ("CharScriptMalphite", "MalphiteShieldBeenHit", 1),
        ("MalphiteShieldEffect", "MalphiteShieldBeenHit", 1),
        ("MissFortuneStrut", "MissFortuneStrutDebuff", 10),
        ("MissFortuneStrutDebuff", "MissFortuneStrutDebuff", 10),
        ("ShenKiAttack", "ShenWayOfTheNinjaCooldown", 1),
        ("LeblancPassive", "LeblancPassiveCooldown", 1),
        ("LeblancMIApplicator", "LeblancPassiveCooldown", 1),
        ("CharScriptKogMaw", "KogMawCausticSpittle", 1),
        ("CharScriptWraith", "LifestealAttack", 1),
        ("RegenerationRune", "MonsterBankSmall", 1),
        ("MonsterBankSmall", "MonsterBankBig", 1),
    ];

    private static string TypeOf(BbBlock block) => block.Param("BuffType") switch
    {
        BbValue.Reference reference => reference.Name,
        BbValue.Text text => text.Value,
        _ => string.Empty,
    };

    [Check("buffs.internal-150.riot-typed-buffs-are-not-internal")]
    public static void RiotTypedBuffsAreNotInternal()
    {
        foreach (var (name, buff, count) in Rows)
        {
            var script = name.StartsWith("CharScript", StringComparison.Ordinal) ? CharScript(name["CharScript".Length..]) : Script(name);
            var adds = script.Walk().Select(entry => entry.Block)
                .Where(block => block.Function == "BBSpellBuffAdd" && block.Text("BuffName") == buff).ToList();
            TestAssert.Equal(count, adds.Count, $"{name} adds {buff}");
            TestAssert.True(adds.All(block => TypeOf(block) == "BUFF_CombatEnchancer"),
                $"{name} adds {buff} as BUFF_CombatEnchancer, as Riot's server sent it: {string.Join(", ", adds.Select(block => TypeOf(block)))}");
        }
    }

    [Check("buffs.internal-312.buffs-the-replays-never-show-are-internal")]
    public static void BuffsTheReplaysNeverShowAreInternal()
    {
        foreach (var (name, buff, count) in Internal312)
        {
            var script = name.StartsWith("CharScript", StringComparison.Ordinal) ? CharScript(name["CharScript".Length..]) : Script(name);
            var adds = script.Walk().Select(entry => entry.Block)
                .Where(block => block.Function == "BBSpellBuffAdd" && block.Text("BuffName") == buff).ToList();
            TestAssert.Equal(count, adds.Count, $"{name} adds {buff}");
            TestAssert.True(adds.All(block => TypeOf(block) == "BUFF_Internal"),
                $"{name} adds {buff} as BUFF_Internal: {string.Join(", ", adds.Select(block => TypeOf(block)))}");
        }
    }
}
