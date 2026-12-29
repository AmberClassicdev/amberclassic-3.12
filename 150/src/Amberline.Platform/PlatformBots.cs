using Amberline.Core;
using Amberline.Data;
using Amberline.Server;
using Amberline.Simulation.Bots;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Platform;

/// <summary>Custom-lobby bot rules shared by the lobby, its DTOs and the match launch.</summary>
public static class PlatformBots
{
    /// <summary>BotParticipant.SKILL_LEVEL_BASIC..HARD in the stock client.</summary>
    public const int MaxSkillLevel = 3;
    private static readonly Lazy<RuneCatalog> Runes = new(() => new RuneCatalog(GameData.Default.Paths), LazyThreadSafetyMode.PublicationOnly);

    /// <summary>
    /// NOT RETAIL (owner, 28 December 2026): every champion the game server plays can be added as a bot. The client's own list is
    /// <see cref="IsClientBot"/>, which Co-op vs. AI still draws from.
    /// </summary>
    public static bool IsBotEnabled(int champion) =>
        AirGameDtos.ChampionNames.TryGetValue(champion, out var name) && BotController.SupportedChampions.Contains(name);

    /// <summary>
    /// The champions the client ships as bots: those with a game_bot_ name in its fontconfig (ChampionCatalog.RetailBot) and a
    /// Bot summoner spell file, as far as the game server runs them. Client 3.12 names 63 and ships the spells of 57 champion folders, one of them
    /// EliseSpiderling, which has no name: 56 are bots. Nocturne, Poppy, Talon, Tryndamere and Urgot have the name alone; Maokai and Yorick
    /// have no spells. Reconstruction: the list Riot's server turned on (Champion.botEnabled) is not in the client.
    /// </summary>
    public static bool IsClientBot(int champion) => IsBotEnabled(champion) && ShippedBots.Value.Contains(AirGameDtos.ChampionNames[champion]);

    private static readonly Lazy<HashSet<string>> ShippedBots = new(() => ChampionCatalog.All
        .Where(champion => champion.RetailBot && BotLoadoutReader.Read(GameData.Default.Paths, champion.Name, 0)?.SummonerSpell1 is not null)
        .Select(champion => champion.Name).ToHashSet(StringComparer.OrdinalIgnoreCase), LazyThreadSafetyMode.PublicationOnly);

    /// <summary>
    /// BotParticipant.updateInternalName: summonerName = champion.skinName + " bot". This is the stock
    /// lobby's own text; the match seat is named by <see cref="MatchName"/>.
    /// </summary>
    public static string DisplayName(int champion) => AirGameDtos.ChampionNames[champion] + " bot";

    /// <summary>
    /// The seat's roster name, sent in RequestRename, CreateHero and the results: the in-game bot name
    /// ("Annie Bot"), see <see cref="GameData.BotName"/>.
    /// </summary>
    public static string MatchName(int champion) => GameData.Default.BotName(AirGameDtos.ChampionNames[champion]);

    /// <summary>BotParticipant.getInternalName: "bot" + "_" + skinName + "_" + teamId.</summary>
    public static string InternalName(int champion, Team team) =>
        "bot_" + AirGameDtos.ChampionNames[champion] + "_" + TeamId(team);

    /// <summary>Team.TEAM_ID_BLUE / TEAM_ID_PURPLE as the String the client stores in BotParticipant.teamId.</summary>
    public static string TeamId(Team team) => team == Team.Order ? "100" : "200";

    /// <summary>
    /// The level as the menu of the owner's lobby shows it (AirLobbyBots): the text the other players see beside the bot's name. The owner's client
    /// sends one of its own, one step off: the menu starts at bot_difficulty_easy, BotParticipant.botSkillLevel at bot_difficulty_basic.
    /// </summary>
    public static string SkillName(int level) => level switch { 0 => "Beginner", 1 => "Intermediate", _ => "Advanced" };

    /// <summary>NOT RETAIL (owner, 28 December 2026): the brain profile of a custom game's bot, by the level chosen for it (BotTuning).</summary>
    public static string ProfileName(int level) => level switch { 0 => "easy", 1 => "normal", _ => "hard" };

    /// <summary>
    /// The match seat for one lobby bot. Spells, runes and masteries come from the shipped
    /// <c>&lt;X&gt;Bot{SummonerSpells&lt;MODE&gt;,Runes,Masteries}.inibin</c>, for the game's mode and the bot's difficulty; the
    /// Basic (eNEWBIE) section ships no runes and no masteries. NOT RETAIL: a champion without files gets the usual pair of its class,
    /// as on the 1.0.0.150 line, and no page here: the launch gives it one (<see cref="PlatformBotPages"/>).
    /// </summary>
    public static MatchPlayer Seat(int champion, Team team, int skillLevel, string? mode = null)
    {
        var name = AirGameDtos.ChampionNames[champion];
        var data = BotLoadoutReader.Read(GameData.Default.Paths, name, skillLevel, mode);
        var spells = data?.SummonerSpell1 is { } first && data.SummonerSpell2 is { } second
            ? SummonerLoadout.ValidatePair(first, second)
            : UsualPair(name);
        var player = WithPages(new MatchPlayer(MatchName(champion), name, team, spells.First, spells.Second, IsBot: true), data);
        _ = MatchRoster.ValidateLoadout(player);
        return player;
    }

    /// <summary>The seat with the runes and masteries of a client bot's files; without files, or with an empty section, it has none.</summary>
    internal static MatchPlayer WithPages(MatchPlayer seat, BotLoadoutData? data)
    {
        // Every listed rune, grouped by its catalog colour and not capped at the lobby slot counts: the retail
        // bot lists reach the game as they are (RunePage.CreateBot).
        int[]? OfColor(RuneColor color)
        {
            if (data is null || data.Runes.Count == 0) return null;
            var ids = data.Runes.Where(id => Runes.Value.Get(id)?.Color == color).ToArray();
            return ids.Length == 0 ? null : ids;
        }
        return seat with
        {
            RedRunes = OfColor(RuneColor.Red), BlueRunes = OfColor(RuneColor.Blue), YellowRunes = OfColor(RuneColor.Yellow), BlackRunes = OfColor(RuneColor.Black),
            Masteries = data is null || data.Masteries.Count == 0 ? null : new Dictionary<int, int>(data.Masteries),
        };
    }

    private static (string First, string Second) UsualPair(string champion) => BrainBuilds.ClassOf(champion) switch
    {
        ChampionClass.Support => SummonerLoadout.ValidatePair("SummonerFlash", "SummonerExhaust"),
        ChampionClass.Marksman => SummonerLoadout.ValidatePair("SummonerFlash", "SummonerHeal"),
        _ => (SummonerLoadout.DefaultFirst, SummonerLoadout.DefaultSecond),
    };
}
