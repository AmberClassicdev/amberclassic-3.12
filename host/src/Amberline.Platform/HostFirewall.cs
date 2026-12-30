using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using Microsoft.CSharp.RuntimeBinder;

namespace Amberline.Platform;

/// <summary>One allow rule: its name, the program it names, its protocol ("TCP" or "UDP") and its local port or range.</summary>
public sealed record FirewallRule(string Name, string Program, string Protocol, string LocalPort);

/// <summary>
/// One rule as Windows Firewall holds it. The states are Windows' own numbers and switches, never printed text, so they read the same in
/// every display language. <see cref="Profiles"/> is a sum of 1 (Domain), 2 (Private) and 4 (Public); <see cref="Protocol"/> is the IP
/// protocol number; <see cref="LocalPorts"/> is a port, a range, a list, or "*" for any.
/// </summary>
public sealed record ShownRule(string Name, bool Enabled = false, bool Inbound = false, bool Allows = false, int Profiles = 0, int Protocol = 0,
    string LocalPorts = "", string Program = "")
{
    public const int EveryProfile = 1 | 2 | 4;

    /// <summary>
    /// A rule from the values of Windows' INetFwRule: direction 1 is inbound (NET_FW_RULE_DIR_IN), action 1 allows and 0 blocks (NET_FW_ACTION),
    /// every network type is 0x7FFFFFFF (NET_FW_PROFILE2_ALL). A program path may hold environment variables.
    /// </summary>
    public static ShownRule FromWindows(string? name, bool enabled, int direction, int action, int profiles, int protocol, string? localPorts, string? program) =>
        new(name ?? "", enabled, direction == 1, action == 1, profiles & EveryProfile, protocol, localPorts ?? "", Environment.ExpandEnvironmentVariables(program ?? ""));
}

/// <summary>The elevated command: a program by its full path and its arguments. Nothing is looked up on PATH.</summary>
public sealed record ElevatedCommand(string FileName, string Arguments);

/// <summary>
/// What one press of the allow button did: the state after the run (null when the prompt was declined or nothing ran), whether the Windows
/// prompt was declined, or the card of a refusal (nothing elevated, because a program path has a character the command line cannot carry).
/// </summary>
/// Batch 856: <see cref="Shown"/>, the read-back the state came from, so a caller can judge a part of the rules on its own.
public sealed record FirewallAttempt(FirewallState? State, bool Declined, FirewallProblem? Refusal, IReadOnlyList<ShownRule>? Shown = null);

/// <summary>
/// What the read-back says about the host's two rules: the worst of the two, in this order (a later value is worse).
/// </summary>
public enum FirewallState
{
    /// <summary>Both rules are enabled inbound allows for their program, protocol and ports, on Domain, Private and Public.</summary>
    Allowed,
    /// <summary>A rule allows its program but not every network type.</summary>
    SomeNetworks,
    /// <summary>A rule of the same name names another program file (a moved or updated folder).</summary>
    OtherFolder,
    /// <summary>
    /// Our rule allows its program but not all of its ports: Settings' Games at the same time grew past the rule's game ports (batch 684).
    /// A rule wider than the ports still allows them, so fewer games need no new rule.
    /// </summary>
    OtherPorts,
    /// <summary>No enabled allow rule of the name for its program, protocol and ports.</summary>
    Missing,
    /// <summary>An enabled block rule names one of the programs; a block beats any allow rule.</summary>
    Blocked,
    /// <summary>Windows Firewall did not answer, or gave no rule.</summary>
    Unreadable,
}

/// <summary>A problem card for the host page: the short code for an issue report, what happened and what to do.</summary>
public sealed record FirewallProblem(string Code, string Message, string WhatToDo);

/// <summary>
/// NOT RETAIL: retail had no firewall step (its servers ran on public addresses); a home host lets its two programs in through
/// Windows Firewall (Amberline Host design, sections 5.2 and 8, batch H4). Two inbound allow rules, each scoped to its program, its
/// protocol and its ports, on every network type. Only <see cref="RunElevatedAsync"/> elevates: it starts System32's cmd.exe with one
/// command line built from code, so Windows asks once and no file is written. Nothing here runs unless the host page asks for it.
/// </summary>
public static class HostFirewall
{
    // Batch 828: the line's name (Folders.FolderMove.HostName), so the 1.0.0.132 install's rules ("Amberline 132 sign-in") never replace
    // or remove the 1.0.0.126 install's ("Amberline sign-in") on the same PC.
    public const string SignInRule = Folders.FolderMove.HostName + " sign-in";
    public const string GamesRule = Folders.FolderMove.HostName + " games";
    /// <summary>
    /// NOT RETAIL (batch 856): "Amberline 132 old sign-in", the third rule the Allow button adds while the host guides the 1.0.0.126 line's old
    /// shortcuts here (<see cref="HostOldShortcuts"/>): TCP on that line's friends' port, for this Platform.
    /// </summary>
    public const string OldSignInRule = Folders.FolderMove.HostName + " old sign-in";

    /// <summary>ERROR_CANCELLED: the user declined the Windows prompt.</summary>
    private const int ErrorCancelled = 1223;

    /// <summary>
    /// The two rules for these program files: the sign-in rule on TCP at the public port, and the games rule on UDP at the game ports
    /// that the match servers take from <paramref name="firstGamePort"/> (<paramref name="games"/> of them). Ports must be 1 to 65535.
    /// </summary>
    public static IReadOnlyList<FirewallRule> Rules(string platformProgram, string serverProgram, int remotePort, int firstGamePort, int games)
    {
        if (remotePort is < 1 or > 65535) throw new ArgumentOutOfRangeException(nameof(remotePort), "The sign-in port is 1 to 65535.");
        if (games < 1) throw new ArgumentOutOfRangeException(nameof(games), "A host runs at least one game.");
        if (firstGamePort < 1 || firstGamePort + (long)games - 1 > 65535)
            throw new ArgumentOutOfRangeException(nameof(firstGamePort), "The game ports must stay within 1 to 65535.");
        var gamePorts = games == 1 ? $"{firstGamePort}" : $"{firstGamePort}-{firstGamePort + games - 1}";
        return
        [
            new FirewallRule(SignInRule, FullPath(platformProgram), "TCP", $"{remotePort}"),
            new FirewallRule(GamesRule, FullPath(serverProgram), "UDP", gamePorts),
        ];
    }

    /// <summary>Batch 856: the old sign-in rule (<see cref="OldSignInRule"/>) for <paramref name="platformProgram"/> on <paramref name="port"/>.</summary>
    public static FirewallRule OldSignIn(string platformProgram, int port) => port is < 1 or > 65535
        ? throw new ArgumentOutOfRangeException(nameof(port), "The old sign-in port is 1 to 65535.")
        : new FirewallRule(OldSignInRule, FullPath(platformProgram), "TCP", $"{port}");

    /// <summary>
    /// The refusal card when a program path has a character that cmd or netsh could read as something else, or null when every path is
    /// safe for the command line. Refused: any character outside plain ASCII, a control character, %, !, ^ and the double quote. A
    /// refusal elevates nothing; the card gives the manual steps.
    /// </summary>
    public static FirewallProblem? Refusal(IReadOnlyList<FirewallRule> rules)
    {
        if (!rules.Any(rule => Unsafe(rule.Program))) return null;
        return new FirewallProblem("A-NET-02",
            "Amberline cannot ask Windows Firewall to allow it from this folder. Its path has a character that Windows cannot pass safely.",
            "Move Amberline to a folder whose path has only plain letters, digits, spaces, dots and dashes, then try again. " +
            "Or allow its two programs by hand in Windows Defender Firewall (" +
            string.Concat(rules.Select(rule => $"{rule.Protocol} {rule.LocalPort} for {rule.Name switch { SignInRule => "sign-in", OldSignInRule => "old sign-in", _ => "games" }}, ")) +
            "every network type).");
    }

    /// <summary>
    /// The one elevated command line: <c>cmd.exe /d /c</c> from the system folder (a full path, never a PATH lookup; <c>/d</c> skips AutoRun
    /// commands), with each netsh call by its full System32 path, chained with <c>&amp;&amp;</c>. Every value comes from code: names and
    /// protocols are fixed, ports are checked numbers, and program paths are checked the way <see cref="Refusal"/> checks them. A delete is
    /// written only for a rule that exists, because a delete that matches nothing would end the chain. Reconstruction: netsh's exit code for
    /// a missing rule is not verified; the rule is therefore never deleted when it is absent. No file is written.
    /// </summary>
    public static ElevatedCommand Command(IReadOnlyList<FirewallRule> rules, IReadOnlyCollection<string> existingNames, string systemDirectory)
    {
        var netsh = Netsh(systemDirectory);
        var steps = new List<string>();
        foreach (var rule in rules)
        {
            CheckRule(rule);
            if (existingNames.Any(name => Same(name, rule.Name)))
                steps.Add($"\"{netsh}\" advfirewall firewall delete rule name=\"{rule.Name}\"");
            steps.Add($"\"{netsh}\" advfirewall firewall add rule name=\"{rule.Name}\" dir=in action=allow program=\"{rule.Program}\" protocol={rule.Protocol} localport={rule.LocalPort} profile=any");
        }
        var chain = string.Join(" && ", steps);
        return new ElevatedCommand(Path.Combine(systemDirectory, "cmd.exe"), $"/d /c \"{chain}\"");
    }

    /// <summary>
    /// Uninstall's one elevated command (batch 641): deletes those of the rules that the read-back <paramref name="shown"/> holds, by
    /// their fixed names, with the same cmd and netsh as <see cref="Command"/>. Null when no rule exists: nothing to ask Windows. Batch 856:
    /// the old sign-in rule too (<see cref="OldSignInRule"/>; only the 1.0.0.132 line ever adds it).
    /// </summary>
    public static ElevatedCommand? RemoveCommand(IReadOnlyList<ShownRule> shown, string systemDirectory)
    {
        var netsh = Netsh(systemDirectory);
        var steps = new[] { SignInRule, GamesRule, OldSignInRule }.Where(name => shown.Any(block => Same(block.Name, name)))
            .Select(name => $"\"{netsh}\" advfirewall firewall delete rule name=\"{name}\"").ToArray();
        return steps.Length == 0 ? null : new ElevatedCommand(Path.Combine(systemDirectory, "cmd.exe"), $"/d /c \"{string.Join(" && ", steps)}\"");
    }

    private static string Netsh(string systemDirectory) => Path.IsPathFullyQualified(systemDirectory) && !Unsafe(systemDirectory)
        ? Path.Combine(systemDirectory, "netsh.exe")
        : throw new ArgumentException("The system folder must be a full path of plain characters.", nameof(systemDirectory));

    /// <summary>
    /// The names of our rules that the read-back found, in any state. After a failed read-back, none: a delete of a rule that is not there
    /// would end the command's chain before its add, so the add runs alone and the read-back after the prompt decides.
    /// </summary>
    public static IReadOnlyList<string> ExistingNames(IReadOnlyList<FirewallRule> rules, IReadOnlyList<ShownRule>? shown)
    {
        if (shown is null) return [];
        return rules.Where(ours => shown.Any(block => Same(block.Name, ours.Name))).Select(ours => ours.Name).ToArray();
    }

    /// <summary>
    /// The state from one read-back (null: the rules could not be read). A block rule for either program wins over everything. Each of our
    /// rules must be an enabled inbound allow with its program, protocol and ports, and must cover Domain, Private and Public; the
    /// result is the worst state of the two rules.
    /// </summary>
    public static FirewallState Evaluate(IReadOnlyList<FirewallRule> rules, IReadOnlyList<ShownRule>? shown)
    {
        if (shown is null) return FirewallState.Unreadable;
        if (shown.Any(block => block.Enabled && !block.Allows && rules.Any(ours => Same(block.Program, ours.Program))))
            return FirewallState.Blocked;
        var worst = FirewallState.Allowed;
        foreach (var ours in rules)
        {
            var named = shown.Where(block => Same(block.Name, ours.Name)).ToArray();
            var state = named.Any(block => Fits(block, ours) && EveryNetwork(block)) ? FirewallState.Allowed
                : named.Any(block => Fits(block, ours)) ? FirewallState.SomeNetworks
                : named.Any(block => !Same(block.Program, ours.Program)) ? FirewallState.OtherFolder
                : named.Any(block => Fits(block, ours with { LocalPort = block.LocalPorts })) ? FirewallState.OtherPorts
                : FirewallState.Missing;
            if (state > worst) worst = state;
        }
        return worst;
    }

    /// <summary>The host page's card for a state, in plain words; null when everything is allowed.</summary>
    public static FirewallProblem? Problem(FirewallState state) => state switch
    {
        FirewallState.Allowed => null,
        FirewallState.SomeNetworks => new("A-NET-02", "Windows lets players in on some network types only.",
            "Choose Allow through Windows Firewall again. Players need every network type."),
        FirewallState.OtherFolder => new("A-NET-02", "Windows Firewall has Amberline's rule for another folder.",
            "Choose Allow through Windows Firewall again to point the rule at this folder."),
        FirewallState.OtherPorts => new("A-NET-02", "Windows Firewall's rule must be updated for the new game ports.",
            "Choose Allow through Windows Firewall to let the new game ports in."),
        FirewallState.Blocked => new("A-NET-02", "Windows Firewall blocks Amberline.",
            "Remove the block rule in Windows Defender Firewall (Advanced settings), then try again."),
        // Reconstruction: the design names no card for an unreadable firewall; it says only what could not be seen.
        // NOT RETAIL: a host on Linux has no Windows Firewall to read or change; its ports are opened by hand.
        FirewallState.Unreadable when OperatingSystem.IsLinux() => new("A-NET-02", "Amberline does not check the firewall of a Linux server.",
            "Open the sign-in port (TCP) and the game ports (UDP) in this server's firewall and at your hosting provider."),
        FirewallState.Unreadable => new("A-NET-02", "Amberline could not read the Windows Firewall rules on this PC.",
            "Check that Windows Firewall is running, then try again."),
        // The tip under the button says what Windows then asks (batch 643: the card said it a second time).
        _ => new("A-NET-02", "Windows Firewall blocks Amberline.", "Choose Allow through Windows Firewall."),
    };

    /// <summary>
    /// The read-back: every rule of Windows Firewall through its own interface (HNetCfg.FwPolicy2), which needs no elevation. It was the text
    /// of <c>netsh advfirewall firewall show rule</c>, whose labels and values are in Windows' display language, so only an English Windows
    /// could be read. Null when Windows Firewall does not answer or gives no rule: Windows always has built-in rules, so none means the rules
    /// were not read (fails closed, never a false "missing").
    /// </summary>
    public static async Task<IReadOnlyList<ShownRule>?> ReadRulesAsync(CancellationToken cancel = default)
    {
        if (!OperatingSystem.IsWindows()) return null;
        return await Task.Run(() =>
        {
            try
            {
                var rules = ReadRules(cancel);
                return rules.Count > 0 ? rules : null;
            }
            catch (Exception ex) when (ex is COMException or InvalidCastException or RuntimeBinderException or UnauthorizedAccessException or IOException)
            {
                Console.Error.WriteLine($"Amberline could not read the Windows Firewall rules: {ex.Message}");
                return null;
            }
        }, cancel);
    }

    private static IReadOnlyList<ShownRule> ReadRules(CancellationToken cancel)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException("Windows Firewall rules exist on Windows only.");
        var rules = new List<ShownRule>();
        dynamic policy = Activator.CreateInstance(Type.GetTypeFromProgID("HNetCfg.FwPolicy2", throwOnError: true)!)!;
        try
        {
            var all = policy.Rules;
            try
            {
                foreach (var rule in all)
                {
                    cancel.ThrowIfCancellationRequested();
                    try
                    {
                        rules.Add(ShownRule.FromWindows((string?)rule.Name, (bool)rule.Enabled, (int)rule.Direction, (int)rule.Action,
                            (int)rule.Profiles, (int)rule.Protocol, (string?)rule.LocalPorts, (string?)rule.ApplicationName));
                    }
                    finally { Marshal.FinalReleaseComObject(rule); }
                }
            }
            finally { Marshal.FinalReleaseComObject(all); }
        }
        finally { Marshal.FinalReleaseComObject(policy); }
        return rules;
    }

    /// <summary>
    /// The one elevated step: the command's program starts with the runas verb, so Windows asks once; the prompt names Windows Command
    /// Processor, Microsoft's cmd.exe. Returns the exit code, or null when the prompt was declined. No check calls this.
    /// </summary>
    public static async Task<int?> RunElevatedAsync(ElevatedCommand command, CancellationToken cancel = default)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException("Windows Firewall rules exist on Windows only.");
        try
        {
            using var shell = Process.Start(new ProcessStartInfo(command.FileName, command.Arguments)
            {
                UseShellExecute = true,
                Verb = "runas",
                WindowStyle = ProcessWindowStyle.Hidden,
            }) ?? throw new InvalidOperationException("The command processor did not start.");
            await shell.WaitForExitAsync(cancel);
            return shell.ExitCode;
        }
        catch (Win32Exception ex) when (ex.NativeErrorCode == ErrorCancelled)
        {
            return null;
        }
    }

    /// <summary>
    /// The page's flow (design 5.2): read the rules; return at once when they are allowed, or when a block rule exists (the command cannot
    /// remove it); refuse without a prompt when a program path has a character the command line cannot carry; otherwise run the one
    /// elevated command and read the rules back. <paramref name="read"/> and <paramref name="run"/> replace the real read-back and the
    /// elevated start (the dashboard's checks pass ones that never read the firewall or elevate); no check calls this with the real ones.
    /// </summary>
    public static async Task<FirewallAttempt> AllowAsync(IReadOnlyList<FirewallRule> rules, CancellationToken cancel = default,
        Func<CancellationToken, Task<IReadOnlyList<ShownRule>?>>? read = null, Func<ElevatedCommand, CancellationToken, Task<int?>>? run = null)
    {
        read ??= ReadRulesAsync;
        run ??= RunElevatedAsync;
        var before = await read(cancel);
        var state = Evaluate(rules, before);
        if (state is FirewallState.Allowed or FirewallState.Blocked) return new FirewallAttempt(state, false, null, before);
        if (Refusal(rules) is { } refusal) return new FirewallAttempt(null, false, refusal, before);
        if (await run(Command(rules, ExistingNames(rules, before), Environment.SystemDirectory), cancel) is null)
            return new FirewallAttempt(null, true, null, before);
        var after = await read(cancel);
        return new FirewallAttempt(Evaluate(rules, after), false, null, after);
    }

    /// <summary>A program path must be a full path; characters that cmd would misread are not an error here, <see cref="Refusal"/> refuses them.</summary>
    private static string FullPath(string path) =>
        Path.IsPathFullyQualified(path) ? path : throw new ArgumentException("The program path must be a full path.", nameof(path));

    /// <summary>Every value on the command line: a plain name, TCP or UDP, ports that are numbers in range, and a plain full program path.</summary>
    private static void CheckRule(FirewallRule rule)
    {
        if (Unsafe(rule.Name) || rule.Protocol is not ("TCP" or "UDP") || !PortsValid(rule.LocalPort) || Unsafe(rule.Program) ||
            !Path.IsPathFullyQualified(rule.Program))
            throw new ArgumentException($"The firewall rule {rule.Name} has a value that the command line cannot carry.", nameof(rule));
    }

    /// <summary>A port or a range "first-last": one to five digits each, within 1 to 65535, the first not above the last.</summary>
    private static bool PortsValid(string text)
    {
        var ends = text.Split('-');
        if (ends.Length > 2 || ends.Any(end => end.Length is < 1 or > 5 || !end.All(char.IsAsciiDigit))) return false;
        var numbers = ends.Select(end => int.Parse(end, CultureInfo.InvariantCulture)).ToArray();
        return numbers.All(number => number is >= 1 and <= 65535) && (numbers.Length == 1 || numbers[0] <= numbers[1]);
    }

    /// <summary>
    /// Characters cmd or netsh could read as something else, even inside double quotes: control characters, anything outside plain ASCII,
    /// and %, !, ^ and the double quote itself.
    /// </summary>
    private static bool Unsafe(string text) => text.Any(c => c is < ' ' or > '~' or '%' or '!' or '^' or '"');

    /// <summary>
    /// A block of our name counts when it is an enabled inbound allow for our program and protocol on at least our ports (batch 684: a
    /// range left from more games at the same time still lets every game in).
    /// </summary>
    private static bool Fits(ShownRule block, FirewallRule ours) =>
        block.Enabled && block.Inbound && block.Allows && Same(block.Program, ours.Program) &&
        block.Protocol == (ours.Protocol == "TCP" ? 6 : 17) && Covers(block.LocalPorts, ours.LocalPort);

    /// <summary>The port or range <paramref name="shown"/> (or "*", any) holds every port of <paramref name="ours"/>; anything else must match exactly.</summary>
    private static bool Covers(string shown, string ours) =>
        Same(shown, ours) || Same(shown, "*") || Ends(shown) is { } wide && Ends(ours) is { } wanted && wide.First <= wanted.First && wanted.Last <= wide.Last;

    /// <summary>A port or a range "first-last" (<see cref="PortsValid"/>) as its two ends; null for anything else ("*", a list).</summary>
    private static (int First, int Last)? Ends(string text)
    {
        text = text.Trim();
        if (!PortsValid(text)) return null;
        var ends = text.Split('-').Select(end => int.Parse(end, CultureInfo.InvariantCulture)).ToArray();
        return (ends[0], ends[^1]);
    }

    private static bool EveryNetwork(ShownRule block) => block.Profiles == ShownRule.EveryProfile;

    private static bool Same(string a, string b) => string.Equals(a.Trim(), b.Trim(), StringComparison.OrdinalIgnoreCase);
}
