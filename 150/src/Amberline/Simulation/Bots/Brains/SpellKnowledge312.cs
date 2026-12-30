// Amber Classic, 3.12 line. What the spells written again for 3.12 do, for the bots: the reworked kits of Garen, Karma, Master Yi, Olaf and Sejuani,
// and the ten champions that came after 1.0.0.150.
// Read by hand from the scripts in 150/scripts/Spells and the numbers of the October 2013 wiki, as SpellKnowledge.cs is (rank 5, ultimates
// rank 3; 0 and 100 ability power; 40 bonus attack damage, base attack damage left out).
namespace Amberline.Simulation.Bots.Brains;

/// <summary>A row here wins over <see cref="SpellKnowledge150.Table"/> and <see cref="SpellKnowledge.Table"/>.</summary>
public static class SpellKnowledge312
{
    public static readonly IReadOnlyDictionary<string, SpellFacts> Table = new Dictionary<string, SpellFacts>(StringComparer.OrdinalIgnoreCase)
    {
        ["GarenQ"] = new(0, 2.5, 0, 0, 0, 186, 0, 0, 0, 0, 0, 0, 0.35, 0, true, SpellMove.None, false, false), // Garen Q
        ["GarenE"] = new(0, 0, 0, 0, 0, 492, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Garen E
        ["GarenR"] = new(0, 0, 0, 0, 0, 525, 0, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Garen R
        ["AlphaStrike"] = new(0, 0, 0, 0, 0, 205, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Blink, false, false), // MasterYi Q
        ["Meditate"] = new(0, 0, 0, 0, 0, 0, 0, 440, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // MasterYi W
        ["Highlander"] = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.45, 0, false, SpellMove.None, false, false), // MasterYi R
        ["OlafAxeThrowCast"] = new(0, 0, 0, 0.55, 2, 290, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Olaf Q
        ["OlafRecklessStrike"] = new(0, 0, 0, 0, 0, 266, 0, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Olaf E
        ["KarmaQ"] = new(0, 0, 0, 0.25, 1.5, 260, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Karma Q
        ["KarmaSpiritBind"] = new(2, 0, 0, 0, 0, 260, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Karma W
        ["KarmaSolKimShield"] = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 240, 240, 0, 0.6, 0.6, false, SpellMove.None, false, false), // Karma E
        // The added champion (AddedChampions): Karma before V3.5.
        ["KarmaHeavenlyWave"] = new(0, 0, 0, 0, 0, 230, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Q
        ["KarmaHeavenlyWaveC"] = new(0, 0, 0, 0, 0, 230, 0.6, 0, 145, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Q, Mantra
        ["KarmaSpiritBond"] = new(0, 0, 0, 0.18, 5, 260, 0.7, 0, 0, 0, 0, 0, 0.18, 0.18, false, SpellMove.None, false, false), // W
        ["KarmaSpiritBondC"] = new(0, 0, 0, 0.36, 5, 260, 0.7, 0, 0, 0, 0, 0, 0.36, 0.36, false, SpellMove.None, false, false), // W, Mantra
        ["KarmaSoulShield"] = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 240, 0, 0, 0, false, SpellMove.None, false, false), // E
        ["KarmaSoulShieldC"] = new(0, 0, 0, 0, 0, 240, 0.8, 0, 0, 0, 240, 0, 0, 0, false, SpellMove.None, false, false), // E, Mantra
        ["SejuaniArcticAssault"] = new(0.5, 0, 0, 0, 0, 160, 0.4, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Dash | SpellMove.Displaces, false, false), // Sejuani Q
        ["SejuaniNorthernWinds"] = new(0, 0, 0, 0, 0, 360, 0.9, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani W
        ["SejuaniWintersClaw"] = new(0, 0, 0, 0.7, 2.5, 260, 0.5, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani E
        ["SejuaniGlacialPrisonStart"] = new(1.75, 0, 0, 0.9, 1.75, 350, 0.8, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani R
        // The ten champions 3.12 adds.
        ["AatroxQ"] = new(1, 0, 0, 0, 0, 274, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Dash | SpellMove.Displaces, false, false), // Aatrox Q
        ["AatroxE"] = new(0, 0, 0, 0.4, 2.75, 279, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Aatrox E
        ["AatroxR"] = new(0, 0, 0, 0, 0, 400, 1, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Aatrox R
        ["JinxW"] = new(0, 0, 0, 0.7, 2, 266, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Jinx W
        ["JinxE"] = new(1.5, 0, 0, 0, 0, 300, 1, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Jinx E
        ["JinxRWrapper"] = new(0, 0, 0, 0, 0, 245, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Jinx R, before the flight
        ["LissandraQ"] = new(0, 0, 0, 0.28, 1.5, 215, 0.65, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Lissandra Q
        ["LissandraW"] = new(1.6, 0, 0, 0, 0, 230, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Lissandra W
        ["LissandraE"] = new(0, 0, 0, 0, 0, 250, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Lissandra E
        ["LissandraR"] = new(1.5, 0, 0, 0, 0, 350, 0.7, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Lissandra R
        ["LucianQ"] = new(0, 0, 0, 0, 0, 288, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Lucian Q
        ["LucianW"] = new(0, 0, 0, 0, 0, 220, 0.9, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Lucian W
        ["LucianE"] = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Dash, false, false), // Lucian E
        ["LucianR"] = new(0, 0, 0, 0, 0, 420, 0.6, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Lucian R, six shots of it
        ["NamiQ"] = new(1.5, 0, 0, 0, 0, 295, 0.65, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Nami Q
        ["NamiW"] = new(0, 0, 0, 0, 0, 230, 0.5, 185, 185, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Nami W
        ["NamiR"] = new(0.5, 0, 0, 0.7, 4, 350, 0.7, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Displaces, false, false), // Nami R
        ["QuinnQ"] = new(0, 0, 0, 0, 0, 256, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Quinn Q
        ["QuinnValorQ"] = new(0, 0, 0, 0, 0, 256, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Valor Q
        ["QuinnE"] = new(0, 0, 0, 0.5, 2, 168, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Displaces, false, false), // Quinn E
        ["QuinnValorE"] = new(0, 0, 0, 0.5, 2, 168, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Dash | SpellMove.Displaces, false, false), // Valor E
        ["QuinnRFinale"] = new(0, 0, 0, 0, 0, 220, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Valor R
        ["ThreshQ"] = new(1.5, 0, 0, 0, 0, 240, 0.5, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Displaces, false, false), // Thresh Q
        ["ThreshE"] = new(0, 0, 0, 0.4, 1, 185, 0.4, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Displaces, false, false), // Thresh E
        ["ThreshRPenta"] = new(0, 0, 0, 0.99, 2, 550, 1, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Thresh R
        ["ThreshW"] = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, false, SpellMove.None, false, false), // Thresh W
        ["ViQ"] = new(0, 0, 0, 0, 0, 396, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Dash | SpellMove.Displaces, false, false), // Vi Q, held to the end
        ["ViE"] = new(0, 0, 0, 0, 0, 90, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Vi E
        ["ViR"] = new(1.25, 0, 0, 0, 0, 506, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Dash | SpellMove.Displaces, false, false), // Vi R
        ["ZacQ"] = new(0, 0, 0, 0.4, 2, 230, 0.5, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Zac Q
        ["ZacW"] = new(0, 0, 0, 0, 0, 260, 0, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Zac W, a target of 2000 health
        ["ZacE"] = new(0.5, 0, 0, 0, 0, 240, 0.7, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Dash | SpellMove.Displaces, false, false), // Zac E
        ["ZacR"] = new(1, 0, 0, 0.2, 1, 700, 1, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Displaces, false, false), // Zac R
        ["ZedShuriken"] = new(0, 0, 0, 0, 0, 275, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Zed Q
        ["ZedPBAOEDummy"] = new(0, 0, 0, 0, 0, 212, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.None, false, false), // Zed E
        ["ZedUlt"] = new(0, 0, 0, 0, 0, 150, 0, 0, 0, 0, 0, 0, 0, 0, true, SpellMove.Blink, false, false), // Zed R, its mark left out
        ["CassiopeiaPetrifyingGazeSpell"] = new(2, 0, 0, 0.6, 2, 450, 0.6, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Cassiopeia R, its name since the .150
    };
}
