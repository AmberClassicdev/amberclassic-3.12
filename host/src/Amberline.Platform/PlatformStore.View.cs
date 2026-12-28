using System.Net;
using Amberline.Data;

namespace Amberline.Platform;

public static partial class PlatformStore
{
    /// <summary>
    /// The filters, order and search of a store page, already normalized. <see cref="Params"/> is their URL-encoded form (not HTML-encoded),
    /// which <c>/store/home</c>, the dialog route and a purchase form read back; <see cref="Href"/> is an attribute-ready link to the view.
    /// </summary>
    private sealed record StoreView(string? Kind = null, string Search = "", bool NotOwned = false, string Sort = "name",
        string? RuneType = null, RuneTier? RuneTier = null, string? Currency = null, string? Tag = null, bool OnSale = false,
        bool ChampionOwned = false, bool Limited = false, string? Rarity = null, string? Effect = null)
    {
        /// <summary>Whether nothing narrows the list (the "Show All" box).</summary>
        public bool Unfiltered => this with { Kind = null, Sort = "name" } == new StoreView();

        public IEnumerable<(string Name, string Value)> Pairs()
        {
            if (Kind is not null) yield return ("kind", Kind);
            if (Search.Length > 0) yield return ("search", Search);
            if (NotOwned) yield return ("notOwned", "1");
            if (OnSale) yield return ("sale", "1");
            if (ChampionOwned) yield return ("championOwned", "1");
            if (Limited) yield return ("limited", "1");
            if (Rarity is not null) yield return ("rarity", Rarity);
            if (RuneType is not null) yield return ("runeType", RuneType);
            if (RuneTier is { } tier) yield return ("runeTier", ((int)tier).ToString(System.Globalization.CultureInfo.InvariantCulture));
            if (Effect is not null) yield return ("effect", Effect);
            if (Currency is not null) yield return ("currency", Currency);
            if (Tag is not null) yield return ("tag", Tag);
            yield return ("sort", Sort);
        }

        public string Params => string.Join("&", Pairs().Select(pair => pair.Name + "=" + WebUtility.UrlEncode(pair.Value)));

        public string Href => "/store/home?" + WebUtility.HtmlEncode(Params);
    }

    /// <summary>The view parameters of a request, each through its normalizer; unknown keys are ignored.</summary>
    private static StoreView ReadView(Microsoft.AspNetCore.Http.IQueryCollection query)
    {
        bool On(string name) => query[name].ToString() is "1" or "true";
        return new(NormalizeKind(query["kind"].ToString()), NormalizeSearch(query["search"].ToString()), On("notOwned"),
            NormalizeSort(query["sort"].ToString()), NormalizeRuneType(query["runeType"].ToString()),
            NormalizeRuneTier(ParseRuneTier(query["runeTier"].ToString())), NormalizeCurrency(query["currency"].ToString()),
            NormalizeChampionTag(query["tag"].ToString()), On("sale"), On("championOwned"), On("limited"),
            NormalizeRarity(query["rarity"].ToString()), NormalizeEffect(query["effect"].ToString()));
    }

    /// <summary>The order a tab opens with: newest first where the price list gives release days, otherwise by name.</summary>
    private static string DefaultSort(string? kind) => kind is "CHAMPION" or "CHAMPION_SKIN" ? "date" : "name";

    // An order and its reverse: a second click on the checked Sort By box turns the list around (its box shows the arrow).
    private static string NormalizeSort(string? sort) => sort?.Trim().ToLowerInvariant() switch
    {
        "rp" or "rp-desc" or "ip" or "ip-desc" or "name-desc" or "date" or "date-asc" or "champion" => sort.Trim().ToLowerInvariant(),
        _ => "name",
    };

    private static string? NormalizeRarity(string? value) => value?.Trim().ToLowerInvariant() switch
    {
        "legendary" => "legendary",
        "ultimate" => "ultimate",
        _ => null,
    };

    // The rune book's own categories (AirDtos.RuneEffectCategory), under the names of the store's Effects boxes.
    private static readonly (string Key, string Label, int Category)[] RuneEffects =
        [("abilities", "Abilities", 4), ("defense", "Defense", 5), ("health", "Health", 1), ("mana", "Mana", 2),
         ("physical", "Physical Attack", 3), ("utility", "Utility", 6)];

    private static string? NormalizeEffect(string? value) =>
        RuneEffects.FirstOrDefault(effect => effect.Key == value?.Trim().ToLowerInvariant()).Key;

    /// <summary>The products of a view, in its order.</summary>
    private static IEnumerable<PlatformStoreItem> ItemsOf(StoreView view, PlatformAccount account, PlatformEconomyState economy,
        PlatformStoreCatalog catalog)
    {
        var skins = view.Kind == "CHAMPION_SKIN";
        var runes = view.Kind == "RUNE";
        // Legendary and Ultimate are the 1820 and 3250 RP price classes (the wiki's skin list of October 2013).
        var rarityRp = view.Rarity switch { "legendary" => 1820, "ultimate" => 3250, _ => 0 };
        var category = RuneEffects.FirstOrDefault(effect => effect.Key == view.Effect).Category;
        var items = catalog.Items.Where(item => (view.Kind is null || item.Kind == view.Kind) &&
            (view.Tag is null || view.Kind != "CHAMPION" && !skins ||
                PlatformStoreCatalog.ChampionSearchTags(item.ChampionId).Contains(view.Tag, StringComparer.OrdinalIgnoreCase)) &&
            (view.Search.Length == 0 || SearchText(item, catalog).Contains(view.Search, StringComparison.OrdinalIgnoreCase)) &&
            (!runes || MatchesRune(catalog.RuneContent(item.ContentId), item)) &&
            (!view.OnSale || item.SalePercent > 0) &&
            (!view.Limited || item.Limited) &&
            (!skins || rarityRp == 0 || (item.RegularRpPrice ?? item.RpPrice) == rarityRp) &&
            (!skins || !view.ChampionOwned || IsOwned(catalog.GetChampion(item.ChampionId), account, economy, catalog)) &&
            (!view.NotOwned || !IsOwnedForFilter(item, account, economy, catalog)));
        return SortItems(items, view.Sort, catalog);

        bool MatchesRune(RuneData? rune, PlatformStoreItem item) =>
            (view.RuneType is null || rune?.Color.ToString() == view.RuneType) &&
            (view.RuneTier is null || rune?.Tier == view.RuneTier) &&
            (category == 0 || rune?.Modifiers.Any(modifier => AirDtos.RuneEffectCategory(modifier.Name) == category) == true) &&
            (view.Currency is null || (view.Currency == "IP" ? item.IpPrice : item.RpPrice) is not null);
    }

    private static IEnumerable<PlatformStoreItem> SortItems(IEnumerable<PlatformStoreItem> items, string sort,
        PlatformStoreCatalog catalog) => sort switch
    {
        "rp" => items.OrderBy(item => item.RpPrice ?? int.MaxValue).ThenBy(item => item.Name, NaturalNames),
        "rp-desc" => items.OrderByDescending(item => item.RpPrice ?? 0).ThenBy(item => item.Name, NaturalNames),
        "ip" => items.OrderBy(item => item.IpPrice ?? int.MaxValue).ThenBy(item => item.Name, NaturalNames),
        "ip-desc" => items.OrderByDescending(item => item.IpPrice ?? 0).ThenBy(item => item.Name, NaturalNames),
        "name-desc" => items.OrderByDescending(item => item.Name, NaturalNames),
        // A product without a known release day comes last either way.
        "date" => items.OrderByDescending(item => item.Released ?? DateOnly.MinValue).ThenBy(item => item.Name, NaturalNames),
        "date-asc" => items.OrderBy(item => item.Released ?? DateOnly.MaxValue).ThenBy(item => item.Name, NaturalNames),
        "champion" => items.OrderBy(item => catalog.ChampionContent(item.ChampionId)?.Name ?? string.Empty, NaturalNames).ThenBy(item => item.ContentId),
        _ => items.OrderBy(item => item.Name, NaturalNames),
    };
}
