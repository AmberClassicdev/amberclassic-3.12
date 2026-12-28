using System.Globalization;
using System.Net;
using Amberline.Data;

namespace Amberline.Platform;

public static partial class PlatformStore
{
    /// <summary>
    /// The unlock dialog, drawn over the store view it was opened from (the cards, filters and scroll position stay behind it): the title
    /// "Purchase Item", the X, the item card and one "Unlock With" panel for each currency the item sells in (skins show RP only).
    /// The submit goes to the unchanged secure <c>POST /store/purchase</c> (form token, request id, server-side price and the
    /// stale-price guard); this renderer only presents what that endpoint will charge.
    /// The panel is the one of the October 2013 recordings (https://www.youtube.com/watch?v=MBIL75RJxa4). Reconstruction: the window around it,
    /// placed after an older capture of the same dialog on the size of the client's own 531x510 picture; the wording of the refusal texts.
    /// </summary>
    private static string RenderUnlockDialog(PlatformSessions.StoreSession access, PlatformStoreCatalog catalog,
        PlatformAccount account, PlatformEconomyState economy, PlatformStoreItem item, string state)
    {
        var back = "/store/home?" + WebUtility.HtmlEncode(state) + "#" + CardId(item.Id);
        var reason = Unavailability(item, account, economy, catalog);
        var card = $"<div class=dlg-card>{RenderProductRow(item, account, economy, catalog, dialog: true)}</div>";
        var body = reason is null
            ? RenderPurchaseColumns(access, catalog, economy, item, state)
            : $"<span class=dlg-banner>{Encode(reason)}</span><div class=dlg-note>{Encode(RefusalText(item, account, economy, catalog))}</div>";
        return $"<div class=dlg-wrap><div class=dlg><span class=dlg-title>Purchase Item</span><a class=dlg-close href=\"{back}\" title=\"Close\"></a>{card}{body}</div></div>";
    }

    // The old product page's explanations, in the same order, for an item that cannot be unlocked right now (the home's pictures and
    // a direct link still open its dialog).
    // Reconstruction: the wording of the owned sentences (the old page printed "Owned" alone).
    private static string RefusalText(PlatformStoreItem item, PlatformAccount account, PlatformEconomyState economy,
        PlatformStoreCatalog catalog)
    {
        if (item.Locked)
            return item.Kind == "BUNDLE" ? "This bundle is not available on this server, so it cannot be unlocked."
                : "This champion cannot be played on this server yet, so it cannot be unlocked.";
        if (IsOwned(item, account, economy, catalog))
            return item.Kind switch
            {
                "CHAMPION" => "You already own this champion.",
                "CHAMPION_SKIN" => "You already own this skin.",
                "RUNE" => $"You already hold the most copies of this rune that you can ({OwnershipText(item, economy, catalog)}).",
                "BUNDLE" => "You already own this bundle.",
                "SPELL_BOOK_PAGE" or "RUNE_PAGE" => "You already own this rune page.",
                _ => "You already own this item.",
            };
        if ((item.Kind is "SPELL_BOOK_PAGE" or "RUNE_PAGE") && PlatformAccounts.RunePagesFor(account).Length >= catalog.MaximumRunePages)
            return $"This server allows {catalog.MaximumRunePages} rune pages, and this account has all of them.";
        if (IsUnavailable(item, economy)) return "XP boosts are unavailable at level 30.";
        if (IsBundleUnavailable(item, account, economy, catalog)) return "Requires room for all seven additional rune pages.";
        if (economy.Level < item.MinimumLevel) return $"Requires summoner level {item.MinimumLevel}.";
        if (item.Kind == "CHAMPION_SKIN" && !IsOwned(catalog.GetChampion(item.ChampionId), account, economy, catalog))
            return $"Requires {catalog.ChampionContent(item.ChampionId)?.Name ?? "the champion"} to be owned.";
        return "This item cannot be unlocked right now.";
    }

    // One column per currency (RP left, IP right as in the 2010 dialog), each with its own purchase form and Unlock With button.
    // The form also carries `view`, the filtered view the dialog was opened from (the card links' state): the "Item Unlocked!" page returns to it.
    private static string RenderPurchaseColumns(PlatformSessions.StoreSession access, PlatformStoreCatalog catalog,
        PlatformEconomyState economy, PlatformStoreItem item, string state)
    {
        var maxQuantity = 1;
        if (item.Kind == "RUNE")
        {
            var owned = economy.OwnedRunes?.GetValueOrDefault(item.ContentId) ?? 0;
            maxQuantity = Math.Max(1, catalog.GetRuneQuantityLimit(item.ContentId) - owned);
        }
        var columns = new List<(string Currency, int Price, long Balance)>();
        if (item.RpPrice is int rp) columns.Add(("RP", rp, economy.Rp));
        if (item.IpPrice is int ip) columns.Add(("IP", ip, economy.Ip));
        var html = new System.Text.StringBuilder();
        for (var i = 0; i < columns.Count; i++)
        {
            var (currency, price, balance) = columns[i];
            var influence = currency == "IP";
            var remainder = balance - price;
            var side = columns.Count == 1 ? "only" : i == 0 ? "left" : "right";
            string Number(long value) => value.ToString(CultureInfo.InvariantCulture);
            // The button is put together from purchase_buttons_2.png: a left edge, a middle that repeats, a right edge with the currency's icon.
            const string label = "<i></i>Unlock<b></b>";
            var button = remainder >= 0
                ? $"<button type=submit class=\"dlg-button dlg-unlock\">{label}</button>" : $"<span class=\"dlg-button dlg-unlock off\">{label}</span>";
            var panel = $"<div class=\"dlg-table {currency.ToLowerInvariant()} {side}\"><span class=dlg-with>Unlock With<br>{(influence ? "INFLUENCE POINTS" : "RIOT POINTS")}</span>" +
                $"<span class=\"dlg-label l1\">Current {currency}</span><span class=dlg-bal>{Number(balance)}</span>" +
                $"<span class=\"dlg-label l2\">Cost</span><span class=dlg-minus>-</span><span class=dlg-price{(maxQuantity > 1 ? " id=dlg-price" : string.Empty)}>{Number(price)}</span>" +
                $"<span class=\"dlg-label l3\">Balance</span><span class=\"dlg-rem{(remainder >= 0 ? string.Empty : " neg")}\"{(maxQuantity > 1 ? " id=dlg-rem" : string.Empty)}>{Number(remainder)}</span>{button}</div>";
            if (remainder < 0)
            {
                html.Append(panel);
                continue;
            }
            html.Append($"<form method=post action=\"/store/purchase\" class=dlg-form data-unit=\"{price}\" data-bal=\"{balance}\">" +
                $"<input type=hidden name=formToken value=\"{WebUtility.HtmlEncode(access.FormToken)}\">" +
                $"<input type=hidden name=itemId value=\"{WebUtility.HtmlEncode(item.Id)}\">" +
                $"<input type=hidden name=currency value=\"{currency}\">" +
                $"<input type=hidden name=expectedPrice value=\"{price}\">" +
                $"<input type=hidden name=view value=\"{WebUtility.HtmlEncode(state)}\">" +
                $"<input type=hidden name=requestId value=\"{Guid.NewGuid():D}\">" +
                (maxQuantity > 1
                    ? $"<label class=dlg-qty>Quantity<select name=quantity onchange=\"storeQty(this)\">{string.Join("", Enumerable.Range(1, maxQuantity).Select(quantity => $"<option value=\"{quantity}\">{quantity}</option>"))}</select></label>"
                    : "<input type=hidden name=quantity value=1>") + panel + "</form>");
        }
        return html.ToString();
    }

    private static string RuneLabel(RuneColor color) => color switch
    {
        RuneColor.Red => "Mark", RuneColor.Blue => "Glyph", RuneColor.Yellow => "Seal", _ => "Quintessence",
    };
    private static string Encode(string text) => WebUtility.HtmlEncode(text);
}
