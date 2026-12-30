// Amber Classic, 3.12 line. Skill shots whose slot record only wraps the missile that is really thrown.
namespace Amberline.Simulation.Bots.Brains;

/// <summary>
/// The slot's record of these spells names no line missile (CastType 0) and its MissileSpeed is not the one that flies: the script launches another
/// record. The bots aimed them at where the target stood and did not see the minions in the way. The speed and the width are read from that other
/// record in the client's data; a delay is the time from the press to the launch, or to the hit for a spell that falls, where the slot's own cast time is shorter.
/// </summary>
internal static class Flights312
{
    private static readonly Dictionary<string, (string? Missile, double Delay)> Table = new(StringComparer.OrdinalIgnoreCase)
    {
        ["AatroxE"] = ("AatroxEConeMissile", 0.0),
        ["JinxW"] = ("JinxWMissile", 0.6), ["JinxRWrapper"] = ("JinxR", 0.6), // their OverrideCastTime
        ["LissandraQ"] = ("LissandraQMissile", 0.0), ["LissandraE"] = ("LissandraEMissile", 0.0),
        ["LucianW"] = ("LucianWMissile", 0.0), ["LucianR"] = ("LucianRMissile", 0.0),
        ["NamiR"] = ("NamiRMissile", 0.5), // its OverrideCastTime
        ["QuinnQ"] = ("QuinnQMissile", 0.0),
        ["ThreshQ"] = ("ThreshQMissile", 0.0),
        ["ZedShuriken"] = ("ZedShurikenMisOne", 0.0),
        ["KarmaQ"] = ("KarmaQMissile", 0.0),
        ["OlafAxeThrowCast"] = ("OlafAxeThrow", 0.0),
        ["SejuaniGlacialPrisonStart"] = ("SejuaniGlacialPrison", 0.0),
        ["ShyvanaFireball"] = ("ShyvanaFireballMissile", 0.0),
        // The champions of 1.0.0.150 whose missile stops at the first unit it meets (Light Binding: the second), as seen in simulated
        // matches with the 116 champions.
        ["AhriSeduce"] = ("AhriSeduceMissile", 0.0), ["BandageToss"] = ("SadMummyBandageToss", 0.0), ["BrandBlaze"] = ("BrandBlazeMissile", 0.0),
        ["CaitlynEntrapment"] = ("CaitlynEntrapmentMissile", 0.0), ["EzrealMysticShot"] = ("EzrealMysticShotMissile", 0.0),
        ["InfectedCleaverMissileCast"] = ("InfectedCleaverMissile", 0.0), ["JayceShockBlast"] = ("JayceShockBlastMis", 0.0),
        ["KhazixW"] = ("KhazixWMissile", 0.0), ["LuxLightBinding"] = ("LuxLightBindingMis", 0.0), ["MissileBarrage"] = ("MissileBarrageMissile", 0.0),
        ["NautilusAnchorDrag"] = ("NautilusAnchorDragMissile", 0.0), ["RocketGrab"] = ("RocketGrabMissile", 0.0),
        ["RumbleGrenade"] = ("RumbleGrenadeMissile", 0.0), ["UrgotHeatseekingMissile"] = ("UrgotHeatseekingLineMissile", 0.0),
        // They fall: the bubble 0.7 s after its cast (NamiQ.lua), Aatrox 0.6 s after the press (AatroxQ.lua, AatroxQDescent.lua).
        ["NamiQ"] = (null, 0.95), ["AatroxQ"] = (null, 0.6),
    };

    internal static void Fill(SpellView view)
    {
        if (!Table.TryGetValue(view.Name, out var flight)) return;
        view.CastTime = Math.Max(view.CastTime, flight.Delay);
        if (flight.Missile is null) return;
        var missile = Amberline.Data.GameData.Default.Spell(flight.Missile);
        view.MissileSpeed = missile.MissileSpeed;
        view.LineWidth = Math.Max(view.LineWidth, Amberline.Simulation.Spells.Bb.BbChampionModule.RawCount(missile, "SpellData*LineWidth"));
        view.CastType = 3;
    }
}
