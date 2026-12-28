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
            TestAssert.Equal((copy, "address space: 4 GB (copy written)"), GameAddressSpace.Prepare(stock), "the first start writes the copy");
            TestAssert.Equal((copy, "address space: 4 GB"), GameAddressSpace.Prepare(stock), "the next one takes it");
            TestAssert.Equal(GameAddressSpace.StockSha256, RetailClients.Sha256(stock), "the stock executable is untouched");
            using (var stream = File.OpenRead(copy))
            {
                var headers = new PEReader(stream).PEHeaders;
                TestAssert.True(headers.CoffHeader.Characteristics.HasFlag(Characteristics.LargeAddressAware), "the copy is marked");
                TestAssert.Equal(0, headers.PEHeader!.CertificateTableDirectory.Size, "without the signature that no longer holds");
            }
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
