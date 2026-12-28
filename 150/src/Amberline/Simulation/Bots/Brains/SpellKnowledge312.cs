// Amber Classic, 3.12 line. What the spells written again for 3.12 do, for the bots: the reworked kits of Garen, Karma, Master Yi, Olaf and Sejuani.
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
        ["SejuaniArcticAssault"] = new(0.5, 0, 0, 0, 0, 160, 0.4, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.Dash | SpellMove.Displaces, false, false), // Sejuani Q
        ["SejuaniNorthernWinds"] = new(0, 0, 0, 0, 0, 360, 0.9, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani W
        ["SejuaniWintersClaw"] = new(0, 0, 0, 0.7, 2.5, 260, 0.5, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani E
        ["SejuaniGlacialPrisonStart"] = new(1.75, 0, 0, 0.9, 1.75, 350, 0.8, 0, 0, 0, 0, 0, 0, 0, false, SpellMove.None, false, false), // Sejuani R
    };
}
