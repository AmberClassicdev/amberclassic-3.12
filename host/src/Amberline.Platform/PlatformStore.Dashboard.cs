namespace Amberline.Platform;

public static partial class PlatformStore
{
    /// <summary>
    /// The store home ("Featured"): the banner with its page buttons, "What's New" under it, two "Featured Item" panels and "Top Sellers"
    /// on the right. The line's content is <see cref="StoreLine"/>; the sales the calendar has live today
    /// (<see cref="PlatformStoreCatalog.ActiveSales"/>; none outside a window) follow its first banner.
    /// </summary>
    private static string RenderHomeDashboard(PlatformAccounts accounts, PlatformAccount account, PlatformEconomyState economy,
        string state)
    {
        var catalog = accounts.StoreCatalog;
        // A banner whose item is not on offer (the host's "Offer skins and RP" switch is off) is left out.
        var slides = StoreLine.Banners.Where(banner => catalog.TryGet(banner.ItemId, out _))
            .Select(banner => RenderBanner(banner, catalog.Get(banner.ItemId), catalog, state)).ToList();
        slides.InsertRange(Math.Min(1, slides.Count), catalog.ActiveSales().Select(sale => RenderSaleBanner(sale, catalog)));
        var banners = string.Join("", slides.Select((slide, i) =>
            $"<div class=\"promo-slide{(i == 0 ? " on" : string.Empty)}\" id=promo{i}>{slide}</div>"));
        var pager = string.Join("", slides.Select((_, i) =>
            $"<a href=\"#\" id=promopage{i} class=\"{(i == 0 ? "on" : string.Empty)}\" onclick=\"return storePromo({i},{slides.Count})\">{i + 1}</a>"));

        IEnumerable<PlatformStoreItem> Listed(IEnumerable<string> ids) =>
            ids.Where(id => catalog.TryGet(id, out _)).Select(catalog.Get);
        var cards = string.Join("", Listed(StoreLine.NewItemIds)
            .Select(item => $"<div class=featured-card>{RenderProductRow(item, account, economy, catalog, state)}</div>"));
        var featured = string.Join("", Listed(StoreLine.FeaturedItemIds)
            .Select(item => $"<section class=\"home-panel home-feature\"><h2>Featured Item</h2>{RenderFeaturedItem(item, account, economy, catalog, state)}</section>"));
        var sellers = string.Join("", Listed(StoreLine.TopSellerIds).Select(item => RenderTopSeller(item, account, economy, catalog, state)));
        return $$"""
            <section class="store-frame store-home">
              {{RenderStoreHeader(catalog, null)}}
              <div class=store-panel>
                <section class=home-hero>{{banners}}<div class=promo-pager>{{pager}}</div></section>
                <section class="home-panel home-whats-new"><h2>What's New</h2><div class=home-box>{{cards}}</div></section>
                <aside class=home-sidebar>{{featured}}<section class="home-panel home-sellers"><h2>Top Sellers</h2><div class=home-box>{{sellers}}</div></section></aside>
              </div>
            </section>
            """;
    }

    // Reconstruction: retail's banners were finished pictures from the web. Here the item's own splash stands behind the captured words.
    private static string RenderBanner(StoreBanner banner, PlatformStoreItem item, PlatformStoreCatalog catalog, string state)
    {
        var art = FeaturedImage(item, catalog) is { } image ? $"<img class=promo-splash style=\"left:{banner.Splash.Left}px;top:{banner.Splash.Top}px;width:{banner.Splash.Width}px\" src=\"{Encode(image)}\" alt=\"\">" : string.Empty;
        var title = string.Join("", banner.Title.Select(line => $"<span style=\"font-size:{line.Size}px\">{Encode(line.Text)}</span>"));
        return $"{art}<span class=promo-shade style=\"left:{banner.Splash.Left}px\"></span><span class=promo-kicker>{Encode(banner.Kicker)}</span><h1 class=promo-title>{title}</h1>" +
            $"<p class=promo-text>{string.Join("<br>", banner.Body.Select(Encode))}</p><a class=promo-button href=\"{ItemHref(item, state)}\">UNLOCK</a>";
    }

    // The sale banner: the blue "50% OFF" band, the day it ends, the title, and the first three items side by side. Reconstruction: the pictures
    // are the loading portraits, which are centred on the character (retail cropped each splash by hand), and the words of a skin sale.
    private static string RenderSaleBanner(PlatformStoreSale sale, PlatformStoreCatalog catalog)
    {
        var champions = sale.Kind == "CHAMPION";
        var panels = string.Join("", sale.ItemIds.Take(3).Select((id, i) => catalog.Artwork((champions ? "champion-loading-" : "skin-loading-") + id[(id.IndexOf(':') + 1)..]) is { } image
            ? $"<span class=\"bn-panel bn{i + 1}\"><img src=\"{Encode(image)}\" alt=\"\"></span>" : string.Empty));
        var word = champions ? "CHAMPION" : "SKIN";
        return $"{panels}<span class=\"promo-shade sale\"></span><span class=promo-off><b>{sale.Percent}</b><i>%</i><u>OFF</u></span>" +
            $"<span class=promo-expires>{Encode(sale.Expires.Split(',')[0])}</span><h1 class=\"promo-title sale\"><span>{word}</span><span>SALE</span></h1>" +
            $"<p class=\"promo-text sale\">These {word.ToLowerInvariant()}s are on sale<br>for a limited time!</p>" +
            $"<a class=promo-button href=\"{new StoreView(sale.Kind, OnSale: true, Sort: "date").Href}\">UNLOCK</a>";
    }

    private static string RenderFeaturedItem(PlatformStoreItem item, PlatformAccount account,
        PlatformEconomyState economy, PlatformStoreCatalog catalog, string state)
    {
        var art = CardImage(item, catalog) is { } image ? $"<img src=\"{Encode(image)}\" alt=\"\">" : string.Empty;
        var action = Unavailability(item, account, economy, catalog) is { } reason
            ? $"<span class=state>{Encode(reason)}</span>" : $"<a class=card-action href=\"{ItemHref(item, state)}\">Unlock</a>";
        return $"<div class=\"home-box sidebar-feature\"><a class=sidebar-art href=\"{ItemHref(item, state)}\">{art}</a><strong>{Encode(item.Name)}</strong>" +
            $"<span class=price>{FormatPrice(item, economy)}</span>{action}</div>";
    }

    private static string RenderTopSeller(PlatformStoreItem item, PlatformAccount account,
        PlatformEconomyState economy, PlatformStoreCatalog catalog, string state)
    {
        // A champion shows its square icon, a skin the top of its card.
        var image = item is { Kind: "CHAMPION", ImagePath.Length: > 0 } ? AssetUrl(item.ImagePath) : CardImage(item, catalog);
        var art = image is null ? string.Empty : $"<img{(item.Kind == "CHAMPION" ? " class=icon" : string.Empty)} src=\"{Encode(image)}\" alt=\"\">";
        return $"<div class=sidebar-product><a class=sidebar-art href=\"{ItemHref(item, state)}\">{art}</a><strong>{Encode(item.Name)}</strong>" +
            $"<span class=state>{Encode(Unavailability(item, account, economy, catalog) ?? string.Empty)}</span><span class=price>{FormatPrice(item, economy)}</span></div>";
    }
}
