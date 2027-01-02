using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text.Json;
using Amberline.AirCompanion;

namespace Amberline.LinuxPlay;

/// <summary>
/// NOT RETAIL: one local start of the 3.12 line on a Linux PC. Everything listens on this PC only. The folder it works in:
/// <code>
/// game/      the 3.12 game (League of Legends.exe, DATA, LEVELS, the voices in DATA/Sounds/FMOD)
/// air/       the AIR 3.12 client; the server adds the added champion's files to it
/// projects/lol_game_client/releases/0.0.0.68/   the server scripts
/// serveur/   server/, platform/, play/ (this program) and d3dx9_39.dll
/// donnees/   made here: accounts and games (plateforme/), the AIR copy (air/), the Wine prefix (wine/), logs (journaux/)
/// </code>
/// </summary>
public static class Program
{
    /// <summary>SHA-256 of the 3.12.0.258 game executable (16,367,968 bytes, MD5 dfd1caed6c9ff757f759d2e8a50f756c).</summary>
    private const string GameSha256 = "18523852F72A4DB43A50E2B7B9BDD1761DE3B16830C3AFC922CE5473CF94FD6A";
    private const string Platform = CompanionLine.LocalPlatform;
    private const int MaestroPort = 8393;
    // The platform's own chat rooms, and the loopback address on which it takes the AIR client's main chat (HostChatRelay).
    private const int PlatformChatPort = 5242;
    private const string ChatHost = "127.0.3.12";

    public static async Task<int> Main(string[] args)
    {
        try { return await RunAsync(args); }
        catch (Exception error) when (error is ArgumentException or IOException or InvalidOperationException or UnauthorizedAccessException or
            JsonException or System.ComponentModel.Win32Exception)
        {
            Console.Error.WriteLine("Erreur : " + error.Message);
            return 2;
        }
    }

    private static async Task<int> RunAsync(string[] args)
    {
        var folders = new Folders(Path.GetFullPath(Option(args, "--dossier") ?? Path.Combine(AppContext.BaseDirectory, "..", "..")));
        var wine = new Wine(Option(args, "--wine") ?? "wine", folders.Prefix, args.Contains("--journal-wine"));
        folders.Check();
        Directory.CreateDirectory(folders.Logs);
        if (args.Contains("--verifier"))
        {
            Console.WriteLine("Les fichiers attendus sont là.");
            return 0;
        }

        using var stop = new CancellationTokenSource();
        void Stop(PosixSignalContext signal) { signal.Cancel = true; stop.Cancel(); }
        using var interrupted = PosixSignalRegistration.Create(PosixSignal.SIGINT, Stop);
        using var terminated = PosixSignalRegistration.Create(PosixSignal.SIGTERM, Stop);
        using var closed = PosixSignalRegistration.Create(PosixSignal.SIGHUP, Stop);

        using var platform = await StartPlatformAsync(folders, stop.Token);
        try
        {
            if (args.Contains("--serveur-seul"))
            {
                Console.WriteLine($"Serveur prêt. Créer un compte : {Platform}/register. Ctrl+C pour arrêter.");
                await WaitAsync(platform, stop.Token);
                return 0;
            }
            await wine.PrepareAsync(folders.Direct3D, stop.Token);
            PrepareAir(folders);
            await using var fonts = await FrizFontServer.StartAsync(folders.AirCopy, Console.WriteLine, cacheDirectory: Path.Combine(folders.Data, "polices"));
            using var gameLog = Log(folders, "jeu");
            await using var maestro = new MaestroServer(MaestroPort, request => LaunchGame(folders, wine, request, gameLog)) { GamePath = Wine.PathOf(folders.Game) + "\\" };
            maestro.NativeGameConnected += () => Console.WriteLine("Le jeu est relié au client.");
            await maestro.StartAsync(stop.Token);
            Console.WriteLine($"Créer un compte la première fois : {Platform}/register");

            using var airLog = Log(folders, "air");
            using var air = Start(AirStart(folders, wine), airLog);
            Console.WriteLine("Le client s'ouvre.");
            await WaitAsync(air, stop.Token);
            // A game outlives the client's window: it needs this program's Maestro and server until it ends.
            while (maestro.HasOwnedGame && !stop.IsCancellationRequested) await Task.Delay(1000, CancellationToken.None);
            if (!air.HasExited) await wine.StopAsync();
            return 0;
        }
        finally
        {
            if (platform is { HasExited: false }) platform.Kill(entireProcessTree: true);
        }
    }

    /// <summary>The platform on loopback only; its settings are written once, then kept (the folders are followed at each start).</summary>
    private static async Task<Process> StartPlatformAsync(Folders folders, CancellationToken stop)
    {
        using var http = new HttpClient(new HttpClientHandler { UseProxy = false }) { Timeout = TimeSpan.FromSeconds(2) };
        if (await AnswersAsync(http)) throw new InvalidOperationException($"Un serveur répond déjà sur {Platform}. Fermez-le d'abord.");
        Directory.CreateDirectory(folders.PlatformData);
        var file = Path.Combine(folders.PlatformData, "platform.json");
        var settings = File.Exists(file) ? JsonSerializer.Deserialize<Dictionary<string, object?>>(File.ReadAllText(file))! : [];
        settings["dataRoot"] = folders.Game;
        settings["serverExecutable"] = folders.Server;
        settings["airRoot"] = folders.Air;
        settings["gameHost"] = "127.0.0.1";
        settings["bindAddress"] = "127.0.0.1";
        File.WriteAllText(file, JsonSerializer.Serialize(settings, new JsonSerializerOptions { WriteIndented = true }));

        var start = new ProcessStartInfo(folders.Platform) { WorkingDirectory = Path.GetDirectoryName(folders.Platform)! };
        start.Environment["AMBERLINE_PLATFORM_HOME"] = folders.PlatformData;
        var log = Log(folders, "plateforme");
        var process = Start(start, log);
        process.Exited += (_, _) => log.Dispose();
        for (var wait = Stopwatch.StartNew(); wait.Elapsed < TimeSpan.FromSeconds(60);)
        {
            stop.ThrowIfCancellationRequested();
            if (process.HasExited) throw new IOException($"Le serveur s'est arrêté au démarrage. Journal : {folders.Logs}/plateforme.log");
            if (await AnswersAsync(http)) return process;
            await Task.Delay(300, stop);
        }
        process.Kill(entireProcessTree: true);
        throw new IOException($"Le serveur n'a pas répondu en 60 s. Journal : {folders.Logs}/plateforme.log");
    }

    private static async Task<bool> AnswersAsync(HttpClient http)
    {
        try { return (await http.GetAsync(Platform + "/health")).IsSuccessStatusCode; }
        catch (Exception error) when (error is HttpRequestException or TaskCanceledException) { return false; }
    }

    /// <summary>The AIR client writes in its own folder, so it runs from a copy; only the copy's two .properties files, its sign-up address, its add-bot button, its bot difficulty menu (AirLobbyBots) and the added champion's files (AddedChampionPack) are changed.</summary>
    private static void PrepareAir(Folders folders)
    {
        // The copy is made under another name first: an interrupted copy is never taken for a complete one.
        if (!Directory.Exists(folders.AirCopy))
        {
            Console.WriteLine("Copie du client AIR (la première fois seulement).");
            var partial = folders.AirCopy + ".partiel";
            if (Directory.Exists(partial)) Directory.Delete(partial, recursive: true);
            AirOverlay.Prepare(new AirOverlayOptions(folders.Air, partial, Platform, MaestroPort));
            Directory.Move(partial, folders.AirCopy);
        }
        AirOverlay.Configure(folders.AirCopy, AirOverlay.ParsePlatformUrl(Platform), MaestroPort, CompanionLine.RtmpPort, PlatformChatPort, ChatHost);
        Console.WriteLine(AirLobbyBots.Apply(folders.AirCopy));
        Console.WriteLine(AirTeamSizes.Apply(folders.AirCopy));
        Console.WriteLine(AirTeamViews.Apply(folders.AirCopy));
        // The server, started before, has put the added champion's pack into the game folder; the copy may be older than it.
        AddedChampionPack.Apply(folders.Game, folders.AirCopy, Console.WriteLine);
    }

    /// <summary>The client's LolClient.exe is Adobe's adl.exe: it takes the runtime's folder, the descriptor and the application's folder. The
    /// client drops what comes before "--" (ProcessCommandlineOverridesAction.removeADLArguments); without it, it takes adl's own arguments for a login.</summary>
    private static ProcessStartInfo AirStart(Folders folders, Wine wine) => wine.Start(Path.Combine(folders.AirCopy, "LolClient.exe"), folders.AirCopy,
        ["-runtime", Wine.PathOf(folders.AirCopy), "-nodebug", Wine.PathOf(Path.Combine(folders.AirCopy, "META-INF", "AIR", "application.xml")), Wine.PathOf(folders.AirCopy), "--"]);

    private static Process LaunchGame(Folders folders, Wine wine, MaestroCreateRequest request, TextWriter log)
    {
        var plan = StockClientLauncher.PlanStart(folders.GameExecutable, request, MaestroPort);
        var (executable, addressSpace) = GameAddressSpace.Prepare(folders.GameExecutable);
        Console.WriteLine(addressSpace);
        Console.WriteLine("La partie se lance.");
        return Start(wine.Start(executable, folders.Game, plan.ArgumentList), log);
    }

    private static Process Start(ProcessStartInfo info, TextWriter log)
    {
        info.UseShellExecute = false;
        info.RedirectStandardOutput = info.RedirectStandardError = true;
        var process = new Process { StartInfo = info, EnableRaisingEvents = true };
        void Write(object _, DataReceivedEventArgs line)
        {
            if (line.Data is null) return;
            try { log.WriteLine(line.Data); }
            catch (ObjectDisposedException) { }
        }
        process.OutputDataReceived += Write;
        process.ErrorDataReceived += Write;
        if (!process.Start()) throw new IOException($"{info.FileName} n'a pas démarré.");
        process.BeginOutputReadLine();
        process.BeginErrorReadLine();
        return process;
    }

    private static TextWriter Log(Folders folders, string name) =>
        TextWriter.Synchronized(new StreamWriter(Path.Combine(folders.Logs, name + ".log"), append: false) { AutoFlush = true });

    private static async Task WaitAsync(Process process, CancellationToken stop)
    {
        try { await process.WaitForExitAsync(stop); }
        catch (OperationCanceledException) { }
    }

    private static string? Option(string[] args, string name)
    {
        var index = Array.IndexOf(args, name);
        if (index < 0) return null;
        return index + 1 < args.Length ? args[index + 1] : throw new ArgumentException($"{name} attend une valeur.");
    }

    private sealed record Folders(string Root)
    {
        public string Game => Path.Combine(Root, "game");
        public string GameExecutable => Path.Combine(Game, "League of Legends.exe");
        public string Air => Path.Combine(Root, "air");
        public string Scripts => Path.Combine(Root, "projects", "lol_game_client", "releases", "0.0.0.68");
        public string Server => Path.Combine(Root, "serveur", "server", "Amberline.Server");
        // Runs the game's own movement code beside the match server, which starts no match without it.
        public string ExeHost => Path.Combine(Root, "serveur", "server", "exehost");
        public string Platform => Path.Combine(Root, "serveur", "platform", "Amberline.Platform");
        public string Direct3D => Path.Combine(Root, "serveur", "d3dx9_39.dll");
        public string Data => Path.Combine(Root, "donnees");
        public string PlatformData => Path.Combine(Data, "plateforme");
        public string AirCopy => Path.Combine(Data, "air");
        public string Prefix => Path.Combine(Data, "wine");
        public string Logs => Path.Combine(Data, "journaux");

        public void Check()
        {
            var missing = new[] { GameExecutable, Path.Combine(Game, "DATA", "Sounds", "FMOD", "VOBank_en_US.fsb"), Server, ExeHost, Platform, Direct3D }
                .Where(file => !File.Exists(file)).Concat(new[] { Path.Combine(Game, "LEVELS"), Path.Combine(Scripts, "DATA", "Spells") }.Where(folder => !Directory.Exists(folder)))
                .Select(path => Path.GetRelativePath(Root, path)).Concat(AirSourceLayout.Problems(Air).Select(problem => "air : " + problem)).ToList();
            if (missing.Count > 0) throw new IOException($"Il manque dans {Root} : {string.Join(", ", missing)}.");
            using var game = File.OpenRead(GameExecutable);
            if (Convert.ToHexString(SHA256.HashData(game)) != GameSha256) throw new IOException("League of Legends.exe n'est pas celui du 3.12.0.258.");
        }
    }

    /// <summary>
    /// A Wine prefix of this program's own. The Windows programs get a short list of variables: Wine 9.0 stopped at start with a
    /// large environment, and the desktop's proxy variables have no place in a client that only talks to this PC.
    /// </summary>
    private sealed class Wine(string program, string prefix, bool verbose)
    {
        private static readonly string[] Kept = ["HOME", "PATH", "USER", "LANG", "LC_ALL", "DISPLAY", "XAUTHORITY", "WAYLAND_DISPLAY", "XDG_RUNTIME_DIR",
            "XDG_SESSION_TYPE", "PULSE_SERVER", "DBUS_SESSION_BUS_ADDRESS", "LIBGL_ALWAYS_SOFTWARE", "DRI_PRIME", "__NV_PRIME_RENDER_OFFLOAD",
            "__GLX_VENDOR_LIBRARY_NAME"];

        /// <summary>A Linux path as Wine's Z: drive names it.</summary>
        public static string PathOf(string path) => "Z:" + path.Replace('/', '\\');

        public ProcessStartInfo Start(string executable, string folder, IEnumerable<string> arguments)
        {
            var info = new ProcessStartInfo(program) { WorkingDirectory = folder };
            Clean(info);
            info.ArgumentList.Add(executable);
            foreach (var argument in arguments) info.ArgumentList.Add(argument);
            return info;
        }

        /// <summary>Whether whoever started this program chose the prefix (WINEPREFIX): their whole environment is then kept as it is.</summary>
        private static readonly string? Given = Environment.GetEnvironmentVariable("WINEPREFIX") is { Length: > 0 } value ? value : null;
        private readonly string prefix = Given ?? prefix;

        private void Clean(ProcessStartInfo info)
        {
            if (Given is not null) return;
            var kept = Kept.Select(name => (name, value: Environment.GetEnvironmentVariable(name))).Where(pair => pair.value is not null).ToList();
            info.Environment.Clear();
            foreach (var (name, value) in kept) info.Environment[name] = value;
            info.Environment["WINEPREFIX"] = prefix;
            info.Environment["WINEDEBUG"] = verbose ? "err+all,fixme-all" : "-all";
            // Microsoft's own d3dx9_39.dll: the game stops at its first image with Wine's. The last two: no Mono or Gecko question.
            info.Environment["WINEDLLOVERRIDES"] = "d3dx9_39=n;mscoree=;mshtml=";
        }

        public async Task PrepareAsync(string direct3D, CancellationToken stop)
        {
            if (!File.Exists(Path.Combine(prefix, "system.reg")))
            {
                Console.WriteLine("Préparation de Wine (la première fois seulement).");
                Directory.CreateDirectory(prefix);
                await RunAsync(["wineboot", "-i"], stop);
            }
            // The 32-bit programs' system folder: syswow64 in a 64-bit prefix, system32 in a 32-bit one.
            var windows = Path.Combine(prefix, "drive_c", "windows");
            var system = Path.Combine(windows, Directory.Exists(Path.Combine(windows, "syswow64")) ? "syswow64" : "system32");
            File.Copy(direct3D, Path.Combine(system, "d3dx9_39.dll"), overwrite: true);
        }

        /// <summary>Ends the programs of this prefix only.</summary>
        public Task StopAsync() => RunAsync(["wineboot", "-k"], CancellationToken.None);

        private async Task RunAsync(string[] arguments, CancellationToken stop)
        {
            var info = new ProcessStartInfo(program);
            Clean(info);
            foreach (var argument in arguments) info.ArgumentList.Add(argument);
            using var process = Process.Start(info) ?? throw new IOException($"{program} n'a pas démarré.");
            await process.WaitForExitAsync(stop);
            if (process.ExitCode != 0) throw new IOException($"{program} {string.Join(' ', arguments)} a échoué (code {process.ExitCode}).");
        }
    }
}
