using System.Text.Json;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL (owner's ask, 28 December 2026: ready-made masteries and runes per role for every account): one mastery page and one rune page per
/// role, given at login (<see cref="Give"/>). Each page is given once per account: role-presets.json, beside the accounts, lists what was
/// given, so a page the player renames, changes, empties or deletes stays as the player left it. A player's own page is never changed, and the
/// current pages stay current.
///
/// The pages are pages players of patch 3.12 used: the AvatarInfo packets of fifteen Summoner's Rift games recorded on 3.12.0.251 and 3.12.0.258
/// (141 level 30 pages). The choice among them is this project's. The role is not in the packet: Smite is the jungle, the others follow the
/// champion. Masteries: the page two or more players of the role shared, the one nearest to the role's other pages when there is a tie or none
/// was shared. Runes: the most used rune of each colour in the role; each of the five results is also a whole page one of its players had.
/// </summary>
public sealed class PlatformRolePresets
{
    public sealed record MasteryPreset(string Name, IReadOnlyDictionary<int, int> Talents);
    public sealed record RunePreset(string Name, int Mark, int Seal, int Glyph, int Quintessence)
    {
        /// <summary>The page's slots: marks 1 to 9, seals 10 to 18, glyphs 19 to 27, quintessences 28 to 30.</summary>
        public Dictionary<int, int> Slots() => Enumerable.Range(1, 30)
            .ToDictionary(slot => slot, slot => slot <= 9 ? Mark : slot <= 18 ? Seal : slot <= 27 ? Glyph : Quintessence);
    }

    /// <summary>The mastery pages spend 30 points, so they are given from this level.</summary>
    public const int MasteryLevel = 30;

    /// <summary>The jungle pages' name, which a bot jungler's seat reads too (PlatformGames.JunglerSmite).</summary>
    internal const string Jungle = "Preset Jungle";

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

    // Marks: 5245 attack damage, 5273 magic penetration. Seals: 5317 armor. Glyphs: 5289 magic resist, 5290 scaling magic resist.
    // Quintessences: 5335 attack damage, 5357 ability power. Top, jungle and marksman players used the same runes most.
    public static readonly RunePreset[] Runes =
    [
        new("Preset Top", 5245, 5317, 5289, 5335),
        new(Jungle, 5245, 5317, 5289, 5335),
        new("Preset Mid", 5273, 5317, 5289, 5357),
        new("Preset ADC", 5245, 5317, 5289, 5335),
        // 5289 and 5290 were used as often; 5290 makes the page differ from Mid's.
        new("Preset Support", 5273, 5317, 5290, 5357),
    ];

    private sealed record State(Dictionary<long, string[]> Runes, HashSet<long> Masteries);

    private readonly object _gate = new();
    private readonly string _path;
    private State _state;

    public PlatformRolePresets(string directory)
    {
        Directory.CreateDirectory(directory);
        _path = Path.Combine(directory, "role-presets.json");
        _state = new State([], []);
        if (!File.Exists(_path)) return;
        // Unreadable, the pages still in a book are recognised by name; at worst a page the player deleted comes back once.
        try { _state = JsonSerializer.Deserialize<State>(File.ReadAllText(_path)) is { Runes: not null, Masteries: not null } read ? read : _state; }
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
                var given = _state.Runes.GetValueOrDefault(account.Id) ?? [];
                var now = accounts.AddRunePages(account.Id, Runes.Where(preset => !given.Contains(preset.Name)));
                var masteries = !_state.Masteries.Contains(account.Id) && account.Loadout.SummonerLevel >= MasteryLevel;
                if (masteries) books.Add(account.SummonerId, AirDtos.KnownTalents(account.Loadout.Masteries), Masteries);
                if (now.Length == 0 && !masteries) return account;
                if (now.Length > 0) _state.Runes[account.Id] = [.. given, .. now];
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
            if (_state.Runes.Remove(accountId) | _state.Masteries.Remove(accountId)) Persist();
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
    /// Puts each of <paramref name="presets"/> the account may equip on an empty page that is not current and still has a name the server gave
    /// ("Page 2"), or the preset's own (the host emptied it). Returns the names of the presets now in the book, those already there included.
    /// </summary>
    internal string[] AddRunePages(long accountId, IEnumerable<PlatformRolePresets.RunePreset> presets)
    {
        lock (_gate)
        {
            var account = RequireAccount(accountId);
            var pages = RunePagesFor(account);
            var placed = new List<string>();
            var changed = false;
            foreach (var preset in presets)
            {
                var target = Array.FindIndex(pages, page => page.Name.Equals(preset.Name, StringComparison.OrdinalIgnoreCase));
                if (target >= 0 && (pages[target].Slots.Count > 0 || pages[target].IsCurrent)) { placed.Add(preset.Name); continue; }
                if (target < 0) target = Array.FindIndex(pages, page => !page.IsCurrent && page.Slots.Count == 0 &&
                    System.Text.RegularExpressions.Regex.IsMatch(page.Name, @"^Page \d+( \(\d+\))?$"));
                if (target < 0) continue;
                var slots = preset.Slots();
                try { ValidateSlots(account, slots, equipping: true); }
                catch (ArgumentException) { continue; }
                pages[target] = pages[target] with { Name = preset.Name, Slots = slots };
                placed.Add(preset.Name);
                changed = true;
            }
            if (changed) Change(accountId, stored => stored with { RunePages = pages });
            return [.. placed];
        }
    }
}
