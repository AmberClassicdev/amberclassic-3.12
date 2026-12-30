// The window of the 3.12 duels. duels.py plays, counts and concludes; this shows what it says ("state") and passes on what is asked.
using System.Diagnostics;
using System.Globalization;
using Avalonia;
using Avalonia.Controls.ApplicationLifetimes;

namespace DuelsRobots;

public sealed class App : Application
{
    public override void Initialize() => Ui.Install(this);

    public override void OnFrameworkInitializationCompleted()
    {
        if (ApplicationLifetime is IClassicDesktopStyleApplicationLifetime desktop) desktop.MainWindow = new MainWindow();
        base.OnFrameworkInitializationCompleted();
    }
}

public static class Program
{
    /// <summary>The package's folder: the one that holds duels.sh.</summary>
    public static string Work = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, ".."));

    /// <summary>DuelsRobots [the package's folder]</summary>
    [STAThread]
    public static int Main(string[] args)
    {
        // Numbers on screen with a decimal comma.
        var french = (CultureInfo)CultureInfo.InvariantCulture.Clone();
        french.NumberFormat.NumberDecimalSeparator = ",";
        CultureInfo.DefaultThreadCurrentCulture = CultureInfo.CurrentCulture = french;
        // Asked by "duels.sh check": it must get this far and load its window's library.
        if (args is ["--verifier"]) return typeof(Avalonia.Controls.Window).Assembly.GetTypes().Length > 0 ? 0 : 1;
        if (args.Length > 0) Work = Path.GetFullPath(args[0]);
        return AppBuilder.Configure<App>().UsePlatformDetect().WithInterFont().LogToTrace().StartWithClassicDesktopLifetime(args);
    }

    /// <summary>What one of duels.py's commands answers, in its own words.</summary>
    public static async Task<string> Ask(params string[] words)
    {
        var start = new ProcessStartInfo("bash") { UseShellExecute = false, RedirectStandardOutput = true, RedirectStandardError = true, RedirectStandardInput = true, WorkingDirectory = Work };
        start.ArgumentList.Add(Path.Combine(Work, "duels.sh"));
        foreach (var word in words) start.ArgumentList.Add(word);
        using var process = Process.Start(start)!;
        process.StandardInput.Close();
        var (said, wrong) = (process.StandardOutput.ReadToEndAsync(), process.StandardError.ReadToEndAsync());
        await process.WaitForExitAsync();
        if (process.ExitCode != 0) throw new InvalidOperationException($"{(await wrong).Trim().Split('\n').Last()} {(await said).Trim()}".Trim());
        return (await said).Trim();
    }
}
