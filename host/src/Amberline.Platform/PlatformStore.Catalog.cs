using System.Globalization;
using System.Net;
using Amberline.Data;

namespace Amberline.Platform;

public static partial class PlatformStore
{
    public static string RenderHome(PlatformSessions.StoreSession access, PlatformAccounts accounts,
        string? kind = null, int page = 1, string? search = null, bool notOwned = false, string? sort = null,
        string? runeType = null, int? runeTier = null, string? currency = null, string? tag = null,
        bool focusSearch = false, bool onSale = false, bool championOwned = false, string? dialogItemId = null, string? overlay = null,
        string? focusCard = null)
    {
        _ = page; // Retained for the stock callback; v1.0.0.122 replaced store pagination with scrolling.
        return RenderHome(access, accounts, new StoreView(NormalizeKind(kind), NormalizeSearch(search), notOwned, NormalizeSort(sort),
            NormalizeRuneType(runeType), NormalizeRuneTier(runeTier), NormalizeCurrency(currency), NormalizeChampionTag(tag),
            onSale, championOwned), focusSearch, dialogItemId, overlay, focusCard);
    }

    private static string RenderHome(PlatformSessions.StoreSession access, PlatformAccounts accounts, StoreView view,
        bool focusSearch = false, string? dialogItemId = null, string? overlay = null, string? focusCard = null)
    {
        var account = accounts.Get(access.AccountId);
        var economy = PlatformEconomy.For(account);
        var catalog = accounts.StoreCatalog;
        // State the cards carry into the unlock dialog so that closing it returns to the same filtered view.
        var state = view.Params;
        var dialogItem = dialogItemId is null ? null : catalog.Get(dialogItemId);
        // The dialog comes first in the document so that its art is requested before the hundreds of card images behind it
        // (the real client showed an empty dialog while a rune list was still loading); z-index keeps it on top.
        // focusCard: the card the grid scrolls to when the page itself is the response of a purchase (it has no #card address).
        string Page(string content) => dialogItem is null
            ? Layout("Store", overlay + content, focusCard is null ? string.Empty : $" data-card=\"{Encode(focusCard)}\"")
            : Layout("Store", RenderUnlockDialog(access, catalog, account, economy, dialogItem, state) + content,
                $" data-card=\"{CardId(dialogItem.Id)}\"");

        if (view == new StoreView()) return Page(RenderHomeDashboard(accounts, account, economy, state));

        var products = ItemsOf(view, account, economy, catalog).Select(item => RenderProductRow(item, account, economy, catalog, state)).ToArray();
        var empty = products.Length > 0 ? string.Empty : "<p class=empty>" + (view.Kind switch
        {
            // NOT RETAIL: retail sold both; this server has no such products (their October 2013 list and prices are only partly known).
            "WARD_SKIN" => "Ward skins are not available on this server.",
            "SUMMONER_ICON" => "Every summoner icon is already unlocked on this server.",
            _ => "No products match these filters.",
        }) + "</p>";
        return Page($$"""
            <section class="store-frame store-catalog store-{{(view.Kind ?? "all").ToLowerInvariant()}}">
              {{RenderStoreHeader(catalog, view.Kind)}}
              <div class=store-panel>
                {{RenderFilters(view, focusSearch, catalog.PaidContentOff())}}
                <section class=catalog-panel><div class=catalog-scroll id=catalog-scroll><div class="products {{(view.Kind == "CHAMPION_SKIN" ? "skin-products" : view.Kind == "RUNE" ? "rune-products" : "champion-products")}}">{{string.Join("", products)}}</div>{{empty}}</div></section>
              </div>
            </section>
            """);
    }

    /// <summary>
    /// The thirteen tabs of October 2013, in order. <paramref name="active"/>: the kind of the list shown, null for Featured, or the key of a
    /// page of its own (RP, GIFTS, CODES, PURCHASES; anything else marks no tab).
    /// </summary>
    /// <param name="catalog">
    /// NOT RETAIL (batch 751): while the host's "Offer skins and RP" switch is off (<see cref="PlatformStoreCatalog.PaidContentOff"/>) the header
    /// has no Purchase RP link and no tab whose kind the catalog does not list (Skins, and the kinds sold for RP alone); retail showed them all.
    /// Null (a page that has no catalog at hand) shows them all.
    /// </param>
    private static string RenderStoreHeader(PlatformStoreCatalog? catalog, string? active)
    {
        var listed = catalog?.PaidContentOff() == true ? catalog.Items.Select(item => item.Kind).ToHashSet() : null;
        string Tab(string? key, string label, string href, string css = "store-tab") =>
            $"<a class=\"{css}{(key == active ? " active" : string.Empty)}\" href=\"{href}\">{label}</a>";
        var tabs = new (string? Key, string Label)[]
        {
            (null, "Featured"), ("CHAMPION", "Champions"), ("CHAMPION_SKIN", "Skins"), ("WARD_SKIN", "Ward Skins"),
            ("SUMMONER_ICON", "Summoner Icons"), ("RUNE", "Runes"), ("BOOST", "Boosts"), ("BUNDLE", "Bundles"), ("SPELL_BOOK_PAGE", "Other"),
        }.Where(tab => listed is null || tab.Key is null || listed.Contains(tab.Key))
            .Select(tab => Tab(tab.Key, tab.Label, new StoreView(tab.Key, Sort: DefaultSort(tab.Key)).Href));
        var paid = listed is not null ? string.Empty
            : Tab("RP", "Purchase RP", "/store/rp", "store-rp-link") + Tab("GIFTS", "Gifting Center", "/store/gifts", "store-gift-link");
        return $"<nav class=store-nav>{paid}{string.Join("", tabs)}{Tab("CODES", "Codes", "/store/codes")}{Tab("PURCHASES", "Purchases", "/store/purchases")}</nav>";
    }

    // One box of the filter column. It is a link drawn as a box: the client's WebKit draws a real checkbox in the system's own style.
    private static string CheckBox(string label, bool on, string href, string css = "check") =>
        $"<a class=\"{css}{(on ? " on" : string.Empty)}\" href=\"{href}\"><i></i>{label}</a>";

    /// <summary>
    /// Search, Filters and Sort By. The boxes of Champions, Skins, Bundles and Summoner Icons are those of the 2013 recordings; the rune boxes
    /// are those of a 2015 one. Reconstruction: the boxes of Boosts, Other and Ward Skins. <paramref name="rpOff"/> (NOT RETAIL, batch 751): the
    /// host's "Offer skins and RP" switch is off, so no sale (a sale lowers the RP price) and no RP order.
    /// </summary>
    private static string RenderFilters(StoreView view, bool focusSearch, bool rpOff)
    {
        var kind = view.Kind;
        var boxes = new System.Text.StringBuilder();
        void Box(string label, bool on, StoreView next) => boxes.Append(CheckBox(label, on, next.Href));
        void Caption(string text) => boxes.Append($"<span class=filter-label>{text}</span>");
        void NotOwned() => Box("Not Owned", view.NotOwned, view with { NotOwned = !view.NotOwned });
        void Limited() => Box("Limited Availability", view.Limited, view with { Limited = !view.Limited });
        void ShowAll() => Box("Show All", view.Unfiltered, new StoreView(kind, Sort: view.Sort));

        if (kind is "CHAMPION" or "CHAMPION_SKIN" && !rpOff) Box("On Sale", view.OnSale, view with { OnSale = !view.OnSale });
        switch (kind)
        {
            case "CHAMPION":
                NotOwned();
                foreach (var label in new[] { "Assassin", "Fighter", "Tank", "Mage", "Support" })
                {
                    var tag = label.ToLowerInvariant();
                    Box(label, view.Tag == tag, view with { Tag = view.Tag == tag ? null : tag });
                }
                ShowAll();
                break;
            case "CHAMPION_SKIN":
                Box("Champion Owned", view.ChampionOwned, view with { ChampionOwned = !view.ChampionOwned });
                NotOwned();
                Limited();
                foreach (var label in new[] { "Legendary", "Ultimate" })
                {
                    var rarity = label.ToLowerInvariant();
                    Box(label, view.Rarity == rarity, view with { Rarity = view.Rarity == rarity ? null : rarity });
                }
                ShowAll();
                break;
            case "RUNE":
                Caption("Tier");
                boxes.Append("<span class=tier><select id=rune-tier name=runeTier onchange=\"this.form.submit()\"><option value=\"\">All Tiers</option>" +
                    string.Join("", Enumerable.Range(1, 3).Select(tier => $"<option value={tier}{((int?)view.RuneTier == tier ? " selected" : string.Empty)}>Tier {tier}</option>")) + "</select><i></i></span>");
                Limited();
                NotOwned();
                Caption("Types");
                foreach (var (value, label) in new[] { ("Red", "Mark"), ("Blue", "Glyph"), ("Yellow", "Seal"), ("Black", "Quintessence"), (null, "Show All") })
                    Box(label, view.RuneType == value, view with { RuneType = value });
                Caption("Effects");
                foreach (var (key, label, _) in RuneEffects) Box(label, view.Effect == key, view with { Effect = key });
                Box("Show All", view.Effect is null, view with { Effect = null });
                break;
            case "BUNDLE" or "WARD_SKIN":
                Limited();
                ShowAll();
                break;
            default:
                NotOwned();
                ShowAll();
                break;
        }

        var sorts = new System.Text.StringBuilder();
        // The first click sorts the way the recordings show (newest or cheapest first), a second one turns the list around.
        void Order(string label, string first, string second)
        {
            var on = view.Sort == first || view.Sort == second;
            var down = view.Sort is "date" or "rp-desc" or "ip-desc" or "name-desc";
            sorts.Append(CheckBox(label, on, (view with { Sort = view.Sort == first ? second : first }).Href, down ? "check order down" : "check order"));
        }
        if (kind is null or "CHAMPION" or "CHAMPION_SKIN") Order("Release Date", "date", "date-asc");
        if (kind != "RUNE" && !rpOff) Order("Price (RP)", "rp", "rp-desc");
        if (kind is null or "CHAMPION" or "RUNE") Order("Price (IP)", "ip", "ip-desc");
        Order("Alphabetical", "name", "name-desc");
        if (kind == "CHAMPION_SKIN")
            sorts.Append(CheckBox("Champions", view.Sort == "champion", (view with { Sort = "champion" }).Href, "check order"));

        // What a search or a tier choice keeps: every other part of the view.
        var kept = string.Join("", view.Pairs().Where(pair => pair.Name != "search" && !(kind == "RUNE" && pair.Name == "runeTier"))
            .Select(pair => $"<input type=hidden name={pair.Name} value=\"{Encode(pair.Value)}\">"));
        var search = Encode(view.Search);
        return $$"""
            <aside class=filter-panel>
              <form method=get action="/store/home">{{kept}}
                <section class="filter-block search-block"><button class=block-head type=submit title="Search catalog"><span>Search</span></button>
                  <input id=store-search class=search-box type=text name=search aria-label="Search" value="{{search}}" data-server-search="{{search}}" data-focus="{{(focusSearch ? "1" : "0")}}" maxlength=64 autocomplete=off onkeyup="storeSearchChanged(this)">
                  <input type=hidden id=store-focus-search name=focusSearch value="">
                </section>
                <section class="filter-block boxes-block"><span class=block-head><span>Filters</span></span>{{boxes}}</section>
                <section class="filter-block order-block"><span class=block-head><span>Sort By</span></span>{{sorts}}</section>
              </form>
            </aside>
            """;
    }

    // Why an item cannot be unlocked right now, or null when it can.
    private static string? Unavailability(PlatformStoreItem item, PlatformAccount account, PlatformEconomyState economy,
        PlatformStoreCatalog catalog)
    {
        // NOT RETAIL: "Unavailable" is the red label of the three bundles whose contents this server does not implement (PlatformStoreItem.Locked,
        // set in PlatformStoreCatalog.BuildProducts, refused by Purchase). Since 26 October 2026 (batch 341) every champion and skin plays, so these
        // are the only locked products. The other case is the XP boost at level 30 (IsUnavailable), which the client's own rules also refuse.
        if (item.Locked || IsUnavailable(item, economy)) return "Unavailable";
        if (IsOwned(item, account, economy, catalog)) return item.Kind == "RUNE" ? "Max quantity" : "Owned";
        if (IsBundleUnavailable(item, account, economy, catalog)) return "Requires room for 7 pages";
        if (item.Kind == "CHAMPION_SKIN" && !IsOwned(catalog.GetChampion(item.ChampionId), account, economy, catalog))
            return "Requires Champion";
        return economy.Level < item.MinimumLevel ? $"Level {item.MinimumLevel}" : null;
    }

    // The foot of a card: the price and the Unlock button, which opens the unlock dialog over the same view (/store/item/{id}?{state}). An item
    // that cannot be unlocked shows both dimmed under the reason: white for "Owned", blue for the others (the 2013 recordings).
    private static string CardFooter(PlatformStoreItem item, PlatformEconomyState economy, string? reason, string state)
    {
        var price = $"<span class=price>{FormatPrice(item, economy)}</span>";
        return reason is null
            ? $"<span class=card-footer>{price}<a class=card-action href=\"{ItemHref(item, state)}\">Unlock</a></span>"
            : $"<span class=\"card-footer off\">{price}<span class=card-action>Unlock</span><span class=\"state{(reason is "Owned" or "Max quantity" ? " owned" : string.Empty)}\">{Encode(reason)}</span></span>";
    }

    // The card above its foot is a link. A champion or a skin opens the client's own champion window (StoreController.openInventoryBrowser
    // through the sandbox bridge; ids "champions_<id>" and "championsskin_<globalSkinId>", the paths StoreController builds for the store).
    // Reconstruction: a skin opens its champion's window at that skin, and any other item opens its unlock dialog.
    private static string CardLink(PlatformStoreItem item, string state)
    {
        var champion = "champions_" + item.ChampionId.ToString(CultureInfo.InvariantCulture);
        return item.Kind switch
        {
            "CHAMPION" => $"<a class=card-info href=\"#\" onclick=\"return storeInfo('{champion}','')\"></a>",
            "CHAMPION_SKIN" => $"<a class=card-info href=\"#\" onclick=\"return storeInfo('{champion}','championsskin_{item.ContentId.ToString(CultureInfo.InvariantCulture)}')\"></a>",
            _ => $"<a class=card-info href=\"{ItemHref(item, state)}\"></a>",
        };
    }

    // Anchor of an item's card (the grid scrolls back to it when the dialog closes).
    private static string CardId(string itemId) => "c-" + new string(itemId.Select(c => char.IsAsciiLetterOrDigit(c) || c is '_' or '-' ? c : '-').ToArray());

    private static string ItemHref(PlatformStoreItem item, string state) =>
        $"/store/item/{WebUtility.UrlEncode(item.Id)}?{WebUtility.HtmlEncode(state)}#{CardId(item.Id)}";

    // dialog: the card inside the unlock dialog, with its price and nothing to click.
    private static string RenderProductRow(PlatformStoreItem item, PlatformAccount account,
        PlatformEconomyState economy, PlatformStoreCatalog catalog, string state = "", bool dialog = false)
    {
        var footer = dialog ? $"<span class=card-footer><span class=price>{FormatPrice(item, economy)}</span></span>"
            : CardLink(item, state) + CardFooter(item, economy, Unavailability(item, account, economy, catalog), state);
        var title = $"<span class=card-title title=\"{Encode(item.Name)}\">{Encode(item.Name)}</span>";
        string css, body;
        if (item.Kind == "RUNE")
        {
            var rune = catalog.RuneContent(item.ContentId);
            css = "rune-card rune-" + (rune?.Color.ToString().ToLowerInvariant() ?? "unknown");
            var path = item.ImagePath is { Length: > 0 } own ? own : catalog.Artwork("rune-" + item.ContentId);
            body = $"<span class=rune-header>{title}<span class=rune-effect>{Encode(rune?.Description ?? "Rune")}</span></span>" +
                (path is { Length: > 0 } ? $"<img class=rune-art src=\"{Encode(path)}\" alt=\"\">" : string.Empty);
        }
        else
        {
            var portrait = item.Kind is "CHAMPION" or "CHAMPION_SKIN";
            css = item.Kind == "CHAMPION_SKIN" ? "skin-card" : portrait ? "champion-card" : "icon-card";
            var image = CardImage(item, catalog) is { Length: > 0 } path ? Encode(path) : null;
            body = (image is null ? string.Empty : portrait ? $"<img class=card-art src=\"{image}\" alt=\"\">"
                : $"<span class=card-art style=\"background-image:url('{image}')\"></span>") + title;
        }
        return $"<article id=\"{(dialog ? "dlg-item" : CardId(item.Id))}\" class=\"product {css}\" data-search=\"{Encode(SearchText(item, catalog))}\"><div class=card-body>{body}{footer}</div></article>";
    }

    // The shipped store portraits frame champions and skins for the 156x210 cards.
    private static string? CardImage(PlatformStoreItem item, PlatformStoreCatalog catalog) =>
        item.Kind == "CHAMPION" ? catalog.Artwork("champion-card-" + item.ContentId) ?? FeaturedImage(item, catalog) :
        item.Kind == "CHAMPION_SKIN" && item.ImagePath is { Length: > 0 } path
            ? AssetUrl(path) : FeaturedImage(item, catalog);

    private static string? FeaturedImage(PlatformStoreItem item, PlatformStoreCatalog catalog) =>
        item.Kind == "CHAMPION" ? catalog.Artwork("champion-" + item.ContentId) ??
            (item.ImagePath is { Length: > 0 } championPath ? AssetUrl(championPath) : null) :
        item.Kind == "CHAMPION_SKIN" ? catalog.Artwork("skin-" + item.ContentId) ??
            (item.ImagePath is { Length: > 0 } skinPath ? AssetUrl(skinPath) : null) :
        item.ImagePath is { Length: > 0 } path ? AssetUrl(path) : null;
}
