using Amberline.Core;
using Amberline.Data;
using Amberline.Server;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL (owner's choice, 29 December 2026): runes and masteries, in a custom game at Intermediate and Advanced, for the 60 champions the client
/// ships no usable bot pages for (<see cref="PlatformBots.IsClientBot"/> is false). The client's own 56 bots share five pages, one a class (16 runes
/// and 15 mastery points at both levels; Zyra's and Garen's differ a little): each of the 60 takes the page of its class, read from the files of a
/// client bot that has it. The 56 keep their own; Beginner has none, as in the client.
/// </summary>
public static class PlatformBotPages
{
    /// <summary>
    /// The client bot whose pages <paramref name="champion"/> takes, or null when the client ships its own. Which class a champion is, is a judgement: the
    /// brain's (BrainBuilds.ClassOf), which agrees with the pages players of patches 3.11 to 3.13 had on physical or magic damage, but for Singed: both
    /// recorded pages of his are magic ones.
    /// </summary>
    public static string? ModelOf(int champion) =>
        PlatformBots.IsClientBot(champion) || !AirGameDtos.ChampionNames.TryGetValue(champion, out var name) ? null
        : name == "Singed" ? "Annie" : BrainBuilds.ClassOf(name) switch
        {
            ChampionClass.Mage => "Annie",
            ChampionClass.Marksman => "Ashe",
            ChampionClass.Support => "Sona",
            ChampionClass.Tank => "Shen",
            _ => "Darius",
        };

    /// <summary>Gives the bots of <paramref name="game"/> their pages, once its junglers have theirs (<see cref="PlatformGames.JunglerSmite"/>).</summary>
    internal static MatchPlayer[] Give(PlatformGames.Lobby game, MatchPlayer[] bots) => game.GameMode == GameMaps.TutorialMode ? bots
        : bots.Select((bot, i) => i < game.Bots.Count && game.Bots[i].SkillLevel >= 1 && ModelOf(game.Bots[i].Champion) is { } model &&
            bot is { RedRunes: null, YellowRunes: null, BlueRunes: null, BlackRunes: null, Masteries: null } ? Seat(bot, model, game.Bots[i].SkillLevel) : bot).ToArray();

    private static MatchPlayer Seat(MatchPlayer bot, string model, int skillLevel)
    {
        var seat = PlatformBots.WithPages(bot, BotLoadoutReader.Read(GameData.Default.Paths, model, skillLevel));
        _ = MatchRoster.ValidateLoadout(seat);
        return seat;
    }
}
