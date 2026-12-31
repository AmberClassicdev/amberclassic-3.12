using System.Text.Json;
using Amberline.Server;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL (owner's asks, 28 and 30 December 2026): ready-made pages for every account, given at login (<see cref="Give"/>): one mastery page per
/// role and one rune page per style of play. Each page is given once per account: role-presets.json, beside the accounts, lists what was given, so a
/// page the player changes, empties or deletes afterwards stays as the player left it.
///
/// Mastery pages are pages players of patch 3.12 used: the AvatarInfo packets of fifteen Summoner's Rift games recorded on 3.12.0.251 and
/// 3.12.0.258. Smite is the jungle, the others follow the champion; the page two or more players of the role shared, else the nearest to the others.
///
/// Rune pages are computed, not observed: for each style, the runes that raise a damage-times-survival score the most with the 3.12 client's rune
/// values. The reference fight behind the score (level 9 for most pages, half physical and half magic damage taken, no mana limit) is this
/// project's assumption. The gold page is chosen by hand.
///
/// The first time an account is given the rune pages, any page still carrying the name of an earlier role preset is overwritten, edited or not
/// (owner's choice, 30 December 2026).
/// </summary>
public sealed class PlatformRolePresets
{
    public sealed record MasteryPreset(string Name, IReadOnlyDictionary<int, int> Talents);
    /// <summary>A rune page: the nine marks, nine seals, nine glyphs and three quintessences.</summary>
    public sealed record RunePreset(string Name, int[] Marks, int[] Seals, int[] Glyphs, int[] Quintessences)
    {
        /// <summary>The page's slots: marks 1 to 9, seals 10 to 18, glyphs 19 to 27, quintessences 28 to 30.</summary>
        public Dictionary<int, int> Slots() => Marks.Concat(Seals).Concat(Glyphs).Concat(Quintessences)
            .Select((rune, index) => (rune, index)).ToDictionary(entry => entry.index + 1, entry => entry.rune);
    }

    /// <summary>The mastery pages spend 30 points, so they are given from this level.</summary>
    public const int MasteryLevel = 30;

    /// <summary>The jungle pages' name, which a bot jungler's seat reads too (PlatformGames.JunglerSmite).</summary>
    internal const string Jungle = "Preset Jungle";

    /// <summary>The role rune presets given before the style pages: a page with one of these names is overwritten once.</summary>
    internal static readonly string[] EarlierRuneNames = ["Preset Top", Jungle, "Preset Mid", "Preset ADC", "Preset Support"];

    public static readonly MasteryPreset[] Masteries =
    [
        // 21/9/0, three of the 29 top lane pages.
        new("Preset Top", new Dictionary<int, int> { [512] = 4, [522] = 4, [531] = 3, [532] = 1, [541] = 2, [542] = 2, [551] = 1, [552] = 3, [562] = 1,
            [613] = 4, [621] = 2, [622] = 2, [633] = 1 }),
        // 9/21/0, no page was shared: the nearest to the 27 jungle pages.
        new(Jungle, new Dictionary<int, int> { [512] = 2, [513] = 2, [522] = 4, [532] = 1,
            [611] = 1, [613] = 4, [614] = 2, [621] = 2, [622] = 2, [624] = 1, [633] = 1, [642] = 2, [643] = 3, [652] = 2, [662] = 1 }),
        // 21/0/9, two of the 37 mid lane pages, the nearer to the others of the two shared pages.
        new("Preset Mid", new Dictionary<int, int> { [511] = 1, [513] = 3, [523] = 4, [531] = 3, [533] = 1, [543] = 3, [544] = 1, [553] = 4, [562] = 1,
            [711] = 1, [713] = 3, [714] = 1, [722] = 3, [732] = 1 }),
        // 21/9/0, three of the 28 marksman pages, also the nearest to the others.
        new("Preset ADC", new Dictionary<int, int> { [512] = 4, [522] = 4, [531] = 3, [532] = 1, [541] = 2, [542] = 2, [551] = 1, [552] = 3, [562] = 1,
            [613] = 4, [621] = 3, [622] = 1, [633] = 1 }),
        // 1/12/17, no page was shared: the nearest to the 20 support pages.
        new("Preset Support", new Dictionary<int, int> { [511] = 1, [613] = 4, [621] = 3, [622] = 2, [631] = 2, [633] = 1,
            [711] = 1, [713] = 3, [722] = 3, [724] = 1, [731] = 4, [734] = 1, [741] = 2, [744] = 1, [751] = 1 }),
    ];

    // Marks: 5246 scaling attack damage, 5247 attack speed, 5253 armor penetration, 5256 scaling health, 5273 magic penetration, 5402 hybrid
    // penetration. Seals: 5313 armor penetration, 5316 scaling health, 5317 armor, 5403 gold. Glyphs: 5283 armor penetration, 5287 armor,
    // 5289 magic resist, 5290 scaling magic resist, 5295 cooldown reduction. Quintessences: 5336 scaling attack damage, 5337 attack speed,
    // 5343 armor penetration, 5345 health, 5346 scaling health, 5347 armor, 5350 scaling magic resist, 5367 gold, 5418 hybrid penetration.
    public static readonly RunePreset[] Runes =
    [
        new("Preset Attack", Mix((5247, 6), (5246, 3)), Nine(5316), Nine(5289), Mix((5337, 2), (5345, 1))),
        new("Preset Critical", Nine(5246), Nine(5316), Nine(5290), Mix((5346, 2), (5336, 1))),
        new("Preset AD Spells", Nine(5253), Nine(5316), Nine(5295), Three(5345)),
        new("Preset Assassin", Nine(5253), Nine(5313), Nine(5283), Three(5343)),
        new("Preset Mage", Nine(5273), Nine(5316), Nine(5289), Three(5345)),
        new("Preset Mage CDR", Nine(5273), Nine(5316), Nine(5295), Three(5345)),
        new("Preset Mage Late", Nine(5273), Nine(5316), Nine(5290), Mix((5346, 1), (5350, 2))),
        new("Preset Hybrid", Nine(5402), Nine(5316), Nine(5289), Three(5418)),
        new("Preset Fighter", Nine(5253), Nine(5316), Nine(5289), Three(5345)),
        new("Preset Tank", Nine(5256), Nine(5316), Nine(5289), Three(5345)),
        new(Jungle, Mix((5253, 7), (5247, 2)), Nine(5317), Nine(5287), Mix((5345, 1), (5347, 2))),
        new("Preset Gold", Nine(5273), Nine(5403), Nine(5289), Three(5367)),
    ];

    /// <summary>The runes of a bot that jungles (PlatformGames.JunglerSmite): the earlier jungle preset, unchanged by the style pages.</summary>
    internal static readonly RunePreset BotJungle = new(Jungle, Nine(5245), Nine(5317), Nine(5289), Three(5335));

    private static int[] Nine(int rune) => Mix((rune, 9));
    private static int[] Three(int rune) => Mix((rune, 3));
    private static int[] Mix(params (int Rune, int Count)[] parts) => parts.SelectMany(part => Enumerable.Repeat(part.Rune, part.Count)).ToArray();

    // Styles: the style pages given; Replaced: the accounts whose earlier role pages are gone. A file from before them has neither.
    private sealed record State(Dictionary<long, string[]> Styles, HashSet<long> Masteries, HashSet<long> Replaced);

    private readonly object _gate = new();
    private readonly string _path;
    private State _state;

    public PlatformRolePresets(string directory)
    {
        Directory.CreateDirectory(directory);
        _path = Path.Combine(directory, "role-presets.json");
        _state = new State([], [], []);
        if (!File.Exists(_path)) return;
        // Unreadable, the pages still in a book are recognised by name; at worst a page the player deleted comes back once.
        try
        {
            if (JsonSerializer.Deserialize<State>(File.ReadAllText(_path)) is { Masteries: not null } read)
                _state = new State(read.Styles ?? [], read.Masteries, read.Replaced ?? []);
        }
        catch (JsonException error) { Console.Error.WriteLine($"Role presets: {_path} not read: {error.Message}"); }
    }

    /// <summary>
    /// Gives <paramref name="account"/> the pages it has not had yet and can use: the masteries at level 30 (<see cref="MasteryLevel"/>), a rune page
    /// once the account may equip all its runes and has an empty page for it. What it cannot use yet is tried again at the next login. A page that
    /// cannot be written never stops the login. Returns the account as stored now.
    /// </summary>
    public PlatformAccount Give(PlatformAccounts accounts, PlatformMasteryBooks books, PlatformAccount account)
    {
        lock (_gate)
        {
            try
            {
                var given = _state.Styles.GetValueOrDefault(account.Id) ?? [];
                var replace = !_state.Replaced.Contains(account.Id);
                var (now, earlierLeft) = accounts.AddRunePages(account.Id, Runes.Where(preset => !given.Contains(preset.Name)),
                    replace ? EarlierRuneNames.Except(given) : []);
                var replaced = replace && !earlierLeft;
                var masteries = !_state.Masteries.Contains(account.Id) && account.Loadout.SummonerLevel >= MasteryLevel;
                if (masteries) books.Add(account.SummonerId, AirDtos.KnownTalents(account.Loadout.Masteries), Masteries);
                if (now.Length == 0 && !masteries && !replaced) return account;
                if (now.Length > 0) _state.Styles[account.Id] = [.. given, .. now];
                if (replaced) _state.Replaced.Add(account.Id);
                if (masteries) _state.Masteries.Add(account.Id);
                Persist();
            }
            catch (Exception error) when (error is IOException or UnauthorizedAccessException or ArgumentException)
            {
                Console.Error.WriteLine($"Role presets for account {account.Id} not written: {error.Message}");
            }
            return accounts.Get(account.Id);
        }
    }

    /// <summary>The host emptied the account's pages (<see cref="PlatformAccounts.SetProgress"/>): they are given again once the account can use them.</summary>
    public void Reset(long accountId)
    {
        lock (_gate)
            if (_state.Styles.Remove(accountId) | _state.Masteries.Remove(accountId) | _state.Replaced.Remove(accountId)) Persist();
    }

    private void Persist()
    {
        var temporary = _path + ".tmp";
        File.WriteAllText(temporary, JsonSerializer.Serialize(_state));
        File.Move(temporary, _path, overwrite: true);
    }
}

public sealed partial class PlatformAccounts
{
    /// <summary>
    /// Puts each of <paramref name="presets"/> the account may equip on a page: the one already carrying its name, else one carrying a name of
    /// <paramref name="earlier"/>, else an empty page that is not current and still has a name the server gave ("Page 2"). A page of the preset's
    /// name with runes is left as it is, unless that name is in <paramref name="earlier"/>. Returns the names of the presets now in the book, and
    /// whether a page of an earlier name is still there.
    /// </summary>
    internal (string[] Placed, bool EarlierLeft) AddRunePages(long accountId, IEnumerable<PlatformRolePresets.RunePreset> presets,
        IEnumerable<string> earlier)
    {
        lock (_gate)
        {
            var account = RequireAccount(accountId);
            var pages = RunePagesFor(account);
            var wanted = presets.ToArray();
            var old = new HashSet<string>(earlier, StringComparer.OrdinalIgnoreCase);
            // The pages still to overwrite; one that shares its name with a wanted preset is that preset's.
            var stale = pages.Where(page => old.Contains(page.Name)).Select(page => page.PageId).ToHashSet();
            var placed = new List<string>();
            var loadout = account.Loadout;
            var changed = false;
            foreach (var preset in wanted)
            {
                var target = Array.FindIndex(pages, page => page.Name.Equals(preset.Name, StringComparison.OrdinalIgnoreCase));
                if (target >= 0 && !stale.Contains(pages[target].PageId) && (pages[target].Slots.Count > 0 || pages[target].IsCurrent))
                {
                    placed.Add(preset.Name);
                    continue;
                }
                if (target < 0) target = Array.FindIndex(pages, page => stale.Contains(page.PageId) &&
                    !wanted.Any(other => other.Name.Equals(page.Name, StringComparison.OrdinalIgnoreCase)));
                if (target < 0) target = Array.FindIndex(pages, page => !page.IsCurrent && page.Slots.Count == 0 &&
                    System.Text.RegularExpressions.Regex.IsMatch(page.Name, @"^Page \d+( \(\d+\))?$"));
                if (target < 0) continue;
                var slots = preset.Slots();
                try { ValidateSlots(account, slots, equipping: true); }
                catch (ArgumentException) { continue; }
                stale.Remove(pages[target].PageId);
                pages[target] = pages[target] with { Name = preset.Name, Slots = slots };
                if (pages[target].IsCurrent) loadout = MatchRoster.Validate([ApplyPage(loadout, pages[target], account.Summoner)])[0];
                placed.Add(preset.Name);
                changed = true;
            }
            if (changed) Change(accountId, stored => stored with { RunePages = pages, Loadout = loadout });
            return ([.. placed], stale.Count > 0);
        }
    }
}
