using Amberline.Network.Protocol;
using Amberline.Server;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: what the operator's panel (<see cref="PlatformAdminPage"/>) sets on an account; retail's were Riot's own tools and season rewards.
/// </summary>
public sealed partial class PlatformAccounts
{
    /// <summary>
    /// NOT RETAIL (owner's ask, 28 December 2026: every summoner icon for every account): the icons beyond the stock 0 to 42 that both 3.12 clients
    /// hold, AIR's buddy icon pack and the game's profileIcon files; retail gave them one by one. Left out: 501, AIR's "PLACEHOLDER" picture, which
    /// the game has no file for.
    /// </summary>
    public static readonly int[] UnlockedIcons = [.. Enumerable.Range(502, 73)];

    /// <summary>The icons every player may choose and the panel gives: the stock ones and <see cref="UnlockedIcons"/>.</summary>
    public static bool IsShippedIcon(int icon) => icon is >= 0 and <= MaxProfileIconId || UnlockedIcons.Contains(icon);

    /// <summary>The season reward rank (the profile's banner, the loading screen's frame); null or UNRANKED: none.</summary>
    public void SetSeasonTier(long accountId, string? tier)
    {
        if (tier is not null && !LoadingCard312.Ranks.Contains(tier))
            throw new ArgumentException($"Choose one of these ranks: {string.Join(", ", LoadingCard312.Ranks)}.");
        Change(accountId, account => account with { SeasonTier = tier == LoadingCard312.Ranks[0] ? null : tier });
    }

    /// <summary>The ranked solo league place; null: none. With no place left on the server the client's leagues are off again.</summary>
    public void SetLeague(long accountId, PlatformLeague? league)
    {
        league?.Validate();
        Change(accountId, account => account with { League = league });
    }

    public bool HasLeagues => ListAccounts().Any(account => account.League is not null);

    internal const string IconRefusal = "Choose an icon the 3.12 clients have: 0 to 42 or 502 to 574.";

    public void SetProfileIcon(long accountId, int icon)
    {
        if (!IsShippedIcon(icon)) throw new ArgumentException(IconRefusal);
        Change(accountId, account => account with { ProfileIconId = icon });
    }

    /// <summary>Sets both balances; null leaves one as it is.</summary>
    public void SetBalances(long accountId, long? ip, long? rp)
    {
        if (ip is < 0 or > PlatformEconomy.MaxBalance || rp is < 0 or > PlatformEconomy.MaxBalance)
            throw new ArgumentException($"A balance goes from 0 to {PlatformEconomy.MaxBalance:N0}.");
        if (rp is not null && Controls.PaidContentOff) throw new ArgumentException(RpOff);
        Change(accountId, account =>
        {
            var data = account.Economy is null ? PlatformEconomy.LegacyData() : PlatformEconomy.Copy(account.Economy);
            return account with { Economy = data with { Ip = ip ?? data.Ip, Rp = rp ?? data.Rp } };
        });
    }

    /// <summary>
    /// Sets the summoner level, or level 30 with everything unlocked. A lower level, or the end of "everything unlocked", empties the rune pages and the
    /// masteries, since the account may no longer be allowed them, and an unowned champion or skin gives way to a free one. What was bought stays.
    /// True: they were emptied (the caller resets the mastery book).
    /// </summary>
    public bool SetProgress(long accountId, bool everything, int level)
    {
        if (!everything && level is < 1 or > 30) throw new ArgumentException("A summoner level goes from 1 to 30.");
        var reset = false;
        Change(accountId, account =>
        {
            var data = account.Economy is null ? PlatformEconomy.LegacyData() : PlatformEconomy.Copy(account.Economy);
            var had = data.AllUnlocked;
            var to = everything ? 30 : level;
            reset = to < data.Level || had && !everything;
            data = data with
            {
                AllUnlocked = everything, Level = to, Experience = to == data.Level && to < 30 ? data.Experience : 0,
                OwnedChampions = data.OwnedChampions ?? [], OwnedSkins = data.OwnedSkins ?? [], OwnedRunes = data.OwnedRunes ?? [],
            };
            var changed = account with { Economy = data, Loadout = account.Loadout with { SummonerLevel = to } };
            if (!reset) return changed;
            var champion = PlatformEconomy.ChampionId(changed.Loadout.Champion);
            var plays = champion > 0 && PlatformEconomy.CanPlay(changed, champion, EconomyRules);
            // A full account holds every page the host allows; an account that owns its things one by one starts with two (NewAccount).
            var pages = RunePagesFor(account).OrderBy(page => page.PageId).Take(had && !everything ? 2 : int.MaxValue)
                .Select((page, index) => page with { Slots = [], IsCurrent = index == 0 }).ToArray();
            return changed with
            {
                RunePages = pages,
                Loadout = changed.Loadout with
                {
                    Champion = plays ? changed.Loadout.Champion : DefaultChampion(),
                    SkinId = plays && PlatformEconomy.OwnsSkin(changed, champion * 1000 + changed.Loadout.SkinId) ? changed.Loadout.SkinId : 0,
                    RedRunes = null, YellowRunes = null, BlueRunes = null, BlackRunes = null, Masteries = null,
                },
            };
        });
        return reset;
    }

    private void Change(long accountId, Func<PlatformAccount, PlatformAccount> change)
    {
        lock (_gate)
        {
            var changed = change(RequireAccount(accountId));
            if (changed.Economy is { } economy) ValidateEconomyData(economy);
            MatchRoster.Validate([changed.Loadout]);
            Save(_state with { Accounts = _state.Accounts.Select(a => a.Id == accountId ? changed : a).ToArray() });
        }
    }
}
