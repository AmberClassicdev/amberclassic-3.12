using Amberline.Core;

namespace Amberline.Simulation.Items;

/// <summary>
/// 3.12: the summoner spells some items shorten (client tooltips). They read what the spell's own script and the masteries answered; the
/// shipped summoner scripts know nothing of these items.
/// </summary>
internal static class ItemSummonerCooldown
{
    /// <summary>The enchantment Distortion on each pair of boots: "[client text]".</summary>
    private static readonly HashSet<int> Distortion = [3253, 3258, 3263, 3268, 3273, 3278, 3283];

    /// <summary>Spirit of the Spectral Wraith: "Reduces the cooldown of Smite by 20%".</summary>
    private const int SpectralWraith = 3206;

    /// <summary>Eleisa's Miracle: "[client text]", kept once the item is consumed.</summary>
    private const int EleisasMiracle = 3173;
    private const string EleisasBlessing = "ItemMiraclePermanentBlessing";

    /// <summary>Summoner's Insight's seconds off Flash, which come off after every other reduction (patch notes V1.0.0.152).</summary>
    private const double InsightFlashSeconds = 15.0;

    public static double Apply(Entity hero, string spellName, double seconds, bool summonersInsight)
    {
        if (seconds <= 0.0) return seconds;
        switch (spellName)
        {
            case "SummonerFlash" when summonersInsight:
                return Math.Max(0.0, (seconds + InsightFlashSeconds) * DistortionFactor(hero) - InsightFlashSeconds);
            case "SummonerFlash" or "SummonerHaste" or "SummonerTeleport":
                return seconds * DistortionFactor(hero);
            case "SummonerSmite":
                return hero.Inventory.Any(slot => slot?.ItemId == SpectralWraith) ? seconds * 0.8 : seconds;
            case "SummonerHeal" or "SummonerClairvoyance" or "SummonerMana":
                return hero.Inventory.Any(slot => slot?.ItemId == EleisasMiracle) || hero.Buffs.Any(buff => buff.Name == EleisasBlessing)
                    ? seconds * 0.7 : seconds;
            default:
                return seconds;
        }
    }

    private static double DistortionFactor(Entity hero) =>
        hero.Inventory.Any(slot => slot is not null && Distortion.Contains(slot.ItemId)) ? 0.75 : 1.0;
}
