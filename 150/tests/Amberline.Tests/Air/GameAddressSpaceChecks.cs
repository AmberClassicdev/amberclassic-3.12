using System.Reflection.PortableExecutable;
using Amberline.AirCompanion;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL: <see cref="GameAddressSpace"/> starts a 4 GB copy of the game's executable and leaves the stock one as it is.</summary>
public static class GameAddressSpaceChecks
{
    private const string Stock = "League of Legends.exe";

    [Check("air.p312-4gb-other-executable-started-as-it-is")]
    public static void OtherExecutable() => InFolder(folder =>
    {
        var stock = Path.Combine(folder, Stock);
        File.WriteAllText(stock, "not the game");
        var (executable, state) = GameAddressSpace.Prepare(stock);
        TestAssert.Equal(stock, executable, "an unknown executable is started as it is");
        TestAssert.True(state.Contains("not the 3.12.0.258", StringComparison.Ordinal), state);
        TestAssert.Equal(1, Directory.GetFiles(folder).Length, "nothing is written");
        TestAssert.Equal(RetailClients.GameExecutableSha256, GameAddressSpace.StockSha256, "one pin for the stock executable");
        TestAssert.True(Amberline.Platform.HostFileShare.Private(GameAddressSpace.CopyName, release: true), "the copy is not shared");
        TestAssert.True(!Amberline.Platform.HostFileShare.Private(Stock, release: true), "the stock executable is");
        TestAssert.True(Amberline.Platform.HostFileShare.Private("DATA/Menu_SC4/" + GameFrameLimits.MenuName, release: true), "the copy's menu is not shared");
        TestAssert.True(!Amberline.Platform.HostFileShare.Private("DATA/Menu_SC4/FoundryOptionsMenu.xml", release: true), "the game's own is");
        TestAssert.True(Amberline.Platform.HostFileShare.Private("DATA/Menu_SC4/" + GameInterfaceScale.ShopName, release: true), "the copy's shop is not shared");
        TestAssert.True(!Amberline.Platform.HostFileShare.Private("DATA/Menu_SC4/FoundryItemShop.gfx", release: true), "the game's own is");
        foreach (var own in new[] { "DATA/Menu_SC4/AmberlineTeam8.gfx", "DATA/Menu/HUD/defaults/Amber8H.ini", "DATA/Menu/HUD/Hud2012/Amber8.ini",
                     "DATA/Menu/HUD/Hud2012/Elements/AmberlineTeamFrames.ini" })
            TestAssert.True(Amberline.Platform.HostFileShare.Private(own, release: true), own + " is not shared");
        foreach (var game in new[] { "DATA/Menu_SC4/Scoreboard.gfx", "DATA/Menu/HUD/defaults/FastHUD.ini", "DATA/Menu/HUD/Hud2012/Scenes.ini",
                     "DATA/Menu/HUD/Hud2012/Elements/TeamFrames.ini" })
            TestAssert.True(!Amberline.Platform.HostFileShare.Private(game, release: true), game + " is");
    });

    /// <summary>With the real game folder only (AMBERLINE_DATA_ROOT): the client's files are not in the repository.</summary>
    [Check("air.p312-4gb-copy-of-the-real-executable")]
    public static void RealExecutable()
    {
        var root = Environment.GetEnvironmentVariable("AMBERLINE_DATA_ROOT");
        if (string.IsNullOrEmpty(root) || !File.Exists(Path.Combine(root, Stock))) return;
        if (RetailClients.Sha256(Path.Combine(root, Stock)) != GameAddressSpace.StockSha256) return;
        InFolder(folder =>
        {
            var stock = Path.Combine(folder, Stock);
            var copy = Path.Combine(folder, GameAddressSpace.CopyName);
            File.Copy(Path.Combine(root, Stock), stock);
            TestAssert.Equal(stock, GameAddressSpace.Prepare(stock).Executable, "without the game's options menu, the stock executable");
            var menus = Path.Combine(folder, "DATA", "Menu_SC4");
            Directory.CreateDirectory(menus);
            File.Copy(Path.Combine(root, "DATA", "Menu_SC4", "FoundryOptionsMenu.xml"), Path.Combine(menus, "FoundryOptionsMenu.xml"));
            TestAssert.Equal(stock, GameAddressSpace.Prepare(stock).Executable, "without the game's shop, the stock executable");
            File.Copy(Path.Combine(root, "DATA", "Menu_SC4", "FoundryItemShop.gfx"), Path.Combine(menus, "FoundryItemShop.gfx"));
            TestAssert.Equal(stock, GameAddressSpace.Prepare(stock).Executable, "without the game's scoreboard and interface, the stock executable");
            File.Copy(Path.Combine(root, "DATA", "Menu_SC4", "Scoreboard.gfx"), Path.Combine(menus, "Scoreboard.gfx"));
            foreach (var file in Directory.GetFiles(Path.Combine(root, "DATA", "Menu", "HUD"), "*.ini", SearchOption.AllDirectories)
                         .Where(file => !Path.GetFileName(file).StartsWith("Amber", StringComparison.Ordinal)))
            {
                var target = Path.Combine(folder, Path.GetRelativePath(root, file));
                Directory.CreateDirectory(Path.GetDirectoryName(target)!);
                File.Copy(file, target);
            }
            TestAssert.Equal((copy, "address space: 4 GB (copy written)"), GameAddressSpace.Prepare(stock), "the first start writes the copy");
            TestAssert.Equal((copy, "address space: 4 GB"), GameAddressSpace.Prepare(stock), "the next one takes it");
            TestAssert.Equal(GameAddressSpace.StockSha256, RetailClients.Sha256(stock), "the stock executable is untouched");
            using (var stream = File.OpenRead(copy))
            {
                var headers = new PEReader(stream).PEHeaders;
                TestAssert.True(headers.CoffHeader.Characteristics.HasFlag(Characteristics.LargeAddressAware), "the copy is marked");
                TestAssert.Equal(0, headers.PEHeader!.CertificateTableDirectory.Size, "without the signature that no longer holds");
            }
            var stockMenu = File.ReadAllText(Path.Combine(menus, "FoundryOptionsMenu.xml"));
            var menu = File.ReadAllText(Path.Combine(menus, GameFrameLimits.MenuName));
            foreach (var (value, label) in new[] { (7, "120 FPS"), (8, "144 FPS"), (9, "240 FPS") })
            {
                TestAssert.True(!stockMenu.Contains(label, StringComparison.Ordinal), $"the game's own menu does not know {label}");
                TestAssert.True(menu.Contains($"<option label=\"{label}\" value=\"{value}\" />", StringComparison.Ordinal), $"the menu offers {label}");
            }
            // The shop that was seen at its size in the real client, in 4K, 2560x1440 and 1920x1080.
            TestAssert.Equal("791044840C6A5426828B1F9DA1995474362D4DF2CF72A70A881DB6AA22D7CEDF",
                RetailClients.Sha256(Path.Combine(menus, GameInterfaceScale.ShopName)).ToUpperInvariant(), "the shop's changed copy");
            // The scoreboard of eight rows a side that was seen in the real client, in games of 6 and of 8 a side.
            TestAssert.Equal("384B16E429F8AAAAFB158EF3E00AC3C2759D3F1CE1E791F2F8ADFEF33F323575",
                RetailClients.Sha256(Path.Combine(menus, "AmberlineTeam8.gfx")).ToUpperInvariant(), "the scoreboard's changed copy");
            File.WriteAllText(copy, "damaged");
            TestAssert.Equal((copy, "address space: 4 GB (copy written)"), GameAddressSpace.Prepare(stock), "a damaged copy is written again");
            File.WriteAllText(Path.Combine(folder, GameAddressSpace.OffFile), "");
            TestAssert.Equal(stock, GameAddressSpace.Prepare(stock).Executable, "the off file goes back to the stock executable");
        });
    }

    private static void InFolder(Action<string> check)
    {
        var folder = Path.Combine(Path.GetTempPath(), "address-space-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(folder);
        try { check(folder); }
        finally { Directory.Delete(folder, recursive: true); }
    }
}
