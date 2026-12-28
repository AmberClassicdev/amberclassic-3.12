using RtmpSharp.IO;
using static Amberline.Platform.AirWire;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: the ranked solo league place the operator gives an account (<see cref="PlatformAccounts.SetLeague"/>); retail earned it in ranked games.
/// </summary>
public sealed record PlatformLeague(string Tier, string Division, int Points)
{
    public const string Challenger = "CHALLENGER";
    /// <summary>LeagueSystemTiersEnum.TIER_LIST, lowest first, and LeagueCache.LEAGUE_RANK_ENUM, best first.</summary>
    public static readonly string[] Tiers = ["BRONZE", "SILVER", "GOLD", "PLATINUM", "DIAMOND", Challenger], Divisions = ["I", "II", "III", "IV", "V"];
    /// <summary>100 points open a promotion series (patch 3.01), which this server does not run. Challenger has no division to leave, so its bound is this server's own.</summary>
    public const int MaximumPoints = 100, MaximumChallengerPoints = 9999;

    public void Validate()
    {
        if (!Tiers.Contains(Tier)) throw new ArgumentException($"Choose one of these leagues: {string.Join(", ", Tiers)}.");
        if (!Divisions.Contains(Division) || Tier == Challenger && Division != Divisions[0]) throw new ArgumentException("Choose a division from I to V. Challenger has none.");
        var most = Tier == Challenger ? MaximumChallengerPoints : MaximumPoints;
        if (Points < 0 || Points > most) throw new ArgumentException($"League points go from 0 to {most} in this league.");
    }
}

/// <summary>
/// What AIR 3.12 asks leaguesServiceProxy (CLSServicePlatformImpl): the season 3 leagues, Challenger included, which patch 3.01 brought. Only ranked solo
/// places exist here, given by the operator: no placement, points, series, promotion or decay, whose rules are not sourced. Reconstruction: one league per
/// tier, holding every account of that tier, under a name of the client's own LeagueNames.properties.
/// </summary>
public static class AirLeagueDtos
{
    public const string SoloQueue = "RANKED_SOLO_5x5";

    private static readonly Dictionary<string, string> Names = new()
    {
        ["BRONZE"] = "Garen's Warriors", ["SILVER"] = "Leona's Knights", ["GOLD"] = "Fiora's Duelists", ["PLATINUM"] = "Riven's Blades",
        ["DIAMOND"] = "Zed's Assassins", [PlatformLeague.Challenger] = "Kayle's Archons",
    };

    /// <summary>getMyLeaguePositions: the client shows the best of them to friends (LeagueCache.getTopLeagueForChatPrescence).</summary>
    public static AsObject Positions(PlatformAccounts accounts, PlatformAccount account) => Object(AirProtocolNames.SummonerLeagueItemsDTO,
        ("summonerLeagues", List(account.League is null ? [] : [Item(accounts, account, AirProtocolNames.SummonerLeagueItemDTO)])));

    /// <summary>getAllMyLeagues, getAllLeaguesForPlayer, and getLeaguesForTeam (null: a Ranked Team has no place here).</summary>
    public static AsObject Leagues(PlatformAccounts accounts, PlatformAccount? account) => Object(AirProtocolNames.SummonerLeaguesDTO,
        ("summonerLeagues", List(account?.League is not { } place ? [] : [League(accounts, SoloQueue, place.Tier, account)])));

    /// <summary>getChallengerLeague: null for the team queues and while nobody is in it, which ChallengerTierProvider accepts.</summary>
    public static AsObject? Challenger(PlatformAccounts accounts, string queue) =>
        queue == SoloQueue && Members(accounts, PlatformLeague.Challenger).Length > 0 ? League(accounts, queue, PlatformLeague.Challenger, null) : null;

    private static PlatformAccount[] Members(PlatformAccounts accounts, string tier) =>
        accounts.ListAccounts().Where(account => account.League?.Tier == tier && account.AccessRemovedAt is null).ToArray();

    private static AsObject League(PlatformAccounts accounts, string queue, string tier, PlatformAccount? asked)
    {
        var members = Members(accounts, tier);
        // A disabled account's profile still opens, and the client looks for its name among the entries.
        if (asked is not null && members.All(member => member.Id != asked.Id)) members = [.. members, asked];
        return Object(AirProtocolNames.LeagueListDTO,
            ("queue", queue), ("name", Names[tier]), ("tier", tier),
            ("requestorsName", asked?.Summoner), ("requestorsRank", asked?.League!.Division),
            ("entries", List(members.Select(member => Item(accounts, member, AirProtocolNames.LeagueItemDTO)))));
    }

    private static AsObject Item(PlatformAccounts accounts, PlatformAccount account, string alias)
    {
        var place = account.League!;
        var solo = AirProfileDtos.SoloRecord(account, accounts.ResultsFor(account.Id));
        var item = Object(alias,
            ("playerOrTeamId", account.SummonerId.ToString(System.Globalization.CultureInfo.InvariantCulture)), ("playerOrTeamName", account.Summoner),
            ("queueType", SoloQueue), ("leagueName", Names[place.Tier]), ("tier", place.Tier), ("rank", place.Division),
            ("leaguePoints", place.Points), ("leaguePointsDelta", 0d), ("previousDayLeaguePosition", 0),
            ("wins", solo.Wins), ("losses", solo.Losses), ("miniSeries", null),
            ("hotStreak", false), ("veteran", false), ("freshBlood", false), ("inactive", false),
            // No decay: NaN, an unset Number, passes none of LeagueDecayMessageController's tests.
            ("timeUntilDecay", double.NaN), ("timeLastDecayMessageShown", double.NaN), ("lastPlayed", double.NaN));
        if (alias != AirProtocolNames.SummonerLeagueItemDTO) return item;
        item["gameWinForReward"] = 0;
        item["qualifiedTierReward"] = true;
        return item;
    }
}
