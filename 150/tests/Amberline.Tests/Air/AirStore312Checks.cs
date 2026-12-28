using System.Text.RegularExpressions;
using Amberline.Platform;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.WebUtilities;

namespace Amberline.Tests.Air;

/// <summary>The 3.12 line's store: its home content, its bundles, and a sourced price list that sells only what it names.</summary>
public static class AirStore312Checks
{
    [Check("server.air-store-312-home-shows-october-2013")]
    public static void TheStoreHomeShowsThePatchsChampionAndSkins()
    {
        TestAssert.Equal("champion:222", PlatformStoreCatalog.NewItemIds[0]);
        TestAssert.False(PlatformStoreCatalog.NewItemIds.Any(id => id.StartsWith("champion:60", StringComparison.Ordinal) ||
            id.StartsWith("skin:60", StringComparison.Ordinal)), "nothing of the October 2012 store");
        var catalog = new PlatformStoreCatalog(new PlatformEconomyRules(), Root());
        TestAssert.True(catalog.TryGet("champion:222", out var jinx) && !jinx.Locked, "Jinx is sold");
        TestAssert.False(catalog.TryGetKnown("bundle:gamers-choice-pack", out _), "the pack left the store on 3 June 2013");
    }

    [Check("server.air-store-312-list-sells-only-the-runes-it-names")]
    public static void ASourcedListSellsOnlyTheRunesItNames()
    {
        var champions = string.Join(',', AirGameDtos.AllChampionNames.Keys.Select(id => $$"""{"id":{{id}},"ip":6300,"rp":975}"""));
        var prices = PlatformStorePrices.Parse($$"""
            {"sources":[],"champions":[{{champions}}],"skins":[],"runes":[{"id":5001,"ip":15,"basis":"wiki"}],
             "bundles":[{"id":"bundle:rune-pages-7","rp":2600},{"id":"bundle:champions-bundle","rp":3410},{"id":"bundle:digital-collectors-pack","rp":2520}],
             "runePage":{"ip":6300,"rp":590},
             "boosts":[{"kind":"ip","unit":"days","amount":1,"rp":290},{"kind":"xp","unit":"days","amount":1,"rp":150},
                       {"kind":"ip","unit":"wins","amount":10,"rp":670},{"kind":"xp","unit":"wins","amount":10,"rp":350}]}
            """);
        var listed = new PlatformStoreCatalog(new PlatformEconomyRules(), Root(), prices: prices);
        TestAssert.Equal(1, listed.Items.Count(item => item.Kind == "RUNE"), "only the named rune is sold");
        TestAssert.False(listed.TryGet("rune:5004", out _), "an unlisted rune is no product");
        TestAssert.True(listed.RuneContent(5004) is not null, "its content stays known for an account that holds it");

        var neutral = new PlatformStoreCatalog(new PlatformEconomyRules(), Root(), prices: PlatformStorePrices.Parse(PlatformStorePrices.NeutralJson));
        TestAssert.True(neutral.TryGet("rune:5004", out _), "the neutral list still sells every regular rune");
    }

    /// <summary>The thirteen tabs of the October 2013 store, in order; the two kinds this server does not sell say so.</summary>
    [Check("server.air-store-312-tabs-follow-october-2013")]
    public static void TheTabsFollowTheOctober2013Store() => WithStore((accounts, access) =>
    {
        var home = PlatformStore.RenderHome(access, accounts);
        var last = -1;
        foreach (var tab in new[] { "Purchase RP", "Gifting Center", "Featured", "Champions", "Skins", "Ward Skins", "Summoner Icons", "Runes",
            "Boosts", "Bundles", "Other", "Codes", "Purchases" })
        {
            var at = home.IndexOf($">{tab}</a>", StringComparison.Ordinal);
            TestAssert.True(at > last, tab + " comes next");
            last = at;
        }
        foreach (var kind in new[] { "WARD_SKIN", "SUMMONER_ICON" })
            TestAssert.True(PlatformStore.RenderHome(access, accounts, kind).Contains("not available on this server", StringComparison.Ordinal), kind);
        // The host's "Offer skins and RP" switch off: no RP on any page.
        foreach (var off in new[] { false, true })
        {
            accounts.Controls.PaidContentOff = off;
            foreach (var kind in new[] { null, "CHAMPION", "RUNE", "WARD_SKIN", "SUMMONER_ICON", "SPELL_BOOK_PAGE" })
            {
                var page = Regex.Replace(PlatformStore.RenderHome(access, accounts, kind), "<style[^>]*>.*?</style>", "", RegexOptions.Singleline);
                TestAssert.Equal(!off, Regex.IsMatch(page, @"\bRP\b"), $"RP on {kind ?? "the home"}, switch {(off ? "off" : "on")}");
            }
        }
    });

    /// <summary>The purchase window: one panel per currency with its balance, the price, what is left and a labelled button.</summary>
    [Check("server.air-store-312-purchase-window")]
    public static void ThePurchaseWindowShowsBothCurrencies() => WithStore((accounts, access) =>
    {
        var annie = accounts.StoreCatalog.GetChampion(1);
        var window = PlatformStore.RenderProduct(access, accounts, "champion:1");
        TestAssert.Equal(2, window.Split("class=dlg-form").Length - 1, "one form per currency");
        foreach (var (currency, name, price) in new[] { ("RP", "RIOT POINTS", annie.RpPrice!.Value), ("IP", "INFLUENCE POINTS", annie.IpPrice!.Value) })
        {
            TestAssert.True(window.Contains("Unlock With<br>" + name, StringComparison.Ordinal), name);
            TestAssert.True(window.Contains($"name=currency value=\"{currency}\"", StringComparison.Ordinal), currency);
            TestAssert.True(window.Contains($">Current {currency}</span><span class=dlg-bal>10000<", StringComparison.Ordinal), currency + " balance");
            TestAssert.True(window.Contains($"class=dlg-price>{price}<", StringComparison.Ordinal), currency + " price");
            TestAssert.True(window.Contains($"class=\"dlg-rem\">{10_000 - price}<", StringComparison.Ordinal), currency + " left");
        }
        TestAssert.Equal(2, window.Split("class=\"dlg-button dlg-unlock\"><i></i>Unlock<b></b></button>").Length - 1, "both buttons carry their label");

        var poor = accounts.RegisterPublic("store312poor", "testing-password", "Store Poor", maxed: false);
        var refused = PlatformStore.RenderProduct(access with { AccountId = poor.Id }, accounts, "champion:1");
        TestAssert.Equal(2, refused.Split("dlg-unlock off").Length - 1, "both buttons are off without the points");
        TestAssert.False(refused.Contains("class=dlg-form", StringComparison.Ordinal), "and nothing can be sent");
    });

    /// <summary>Release Date and Limited Availability read the price list; a rune's Effects boxes read the rune book's categories.</summary>
    [Check("server.air-store-312-sort-and-filters")]
    public static void TheListSortsByReleaseAndFilters() => WithStore((accounts, access) =>
    {
        var health = accounts.StoreCatalog.Items.Where(item => item.Kind == "RUNE").First(item => accounts.StoreCatalog.RuneContent(item.ContentId)!
            .Modifiers.Any(modifier => AirDtos.RuneEffectCategory(modifier.Name) == 1));
        var other = accounts.StoreCatalog.Items.Where(item => item.Kind == "RUNE").First(item => accounts.StoreCatalog.RuneContent(item.ContentId)!
            .Modifiers.All(modifier => AirDtos.RuneEffectCategory(modifier.Name) != 1));
        var runes = PlatformStore.RenderView(new QueryCollection(QueryHelpers.ParseQuery("kind=RUNE&effect=health")), access, accounts);
        TestAssert.True(runes.Contains($"id=\"c-rune-{health.ContentId}\"", StringComparison.Ordinal), "a health rune is listed");
        TestAssert.False(runes.Contains($"id=\"c-rune-{other.ContentId}\"", StringComparison.Ordinal), "another is not");

        var prices = PlatformStorePrices.Parse("""
            {"sources":[],"champions":[{"id":1,"ip":450,"rp":260,"released":"2009-02-21"},{"id":222,"ip":6300,"rp":975,"released":"2013-10-10"}],
             "skins":[{"id":412002,"rp":975,"released":"2013-10-04","limited":true}],"runes":[],"bundles":[],"runePage":{"ip":6300,"rp":590},"boosts":[]}
            """);
        TestAssert.Equal(new DateOnly(2013, 10, 10), prices.Released("champion:222"));
        TestAssert.True(prices.Released("champion:103") is null, "a day the list does not give stays unknown");
        TestAssert.True(prices.IsLimitedSkin(412002) && !prices.IsLimitedSkin(222001), "only the listed skin is limited");
    });

    private static void WithStore(Action<PlatformAccounts, PlatformSessions.StoreSession> body)
    {
        var root = Root();
        Directory.CreateDirectory(root);
        try
        {
            using var accounts = new PlatformAccounts(root, root);
            var account = accounts.RegisterPublic("store312", "testing-password", "Store", maxed: false);
            accounts.GrantCurrency(account.Id, 10_000, 10_000, Guid.NewGuid());
            body(accounts, new PlatformSessions.StoreSession("opaque", account.Id, "form-token", DateTimeOffset.UtcNow.AddMinutes(10)));
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    private static string Root() => Path.Combine(Path.GetTempPath(), "league-air-store-312-" + Guid.NewGuid().ToString("N"));
}
