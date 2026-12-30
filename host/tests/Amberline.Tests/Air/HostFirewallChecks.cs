using Amberline.Platform;

namespace Amberline.Tests.Air;

/// <summary>
/// The host's Windows Firewall rules (Amberline Host design, sections 5.2 and 8, batch H4). The elevated command line is compared as
/// text, its refusals and port checks are exercised directly, and the read-back is judged on rules made from the values Windows Firewall's
/// own interface gives. Nothing here runs cmd or netsh, changes the firewall or elevates; only the last check reads the real rules, on Windows.
/// </summary>
public static class HostFirewallChecks
{
    private const string PlatformExe = @"C:\Amberline Host\app\platform\Amberline.Platform.exe";
    private const string ServerExe = @"C:\Amberline Host\app\server\Amberline.Server.exe";
    private const string OtherPlatformExe = @"D:\Old Amberline\app\platform\Amberline.Platform.exe";
    private const string SystemFolder = @"C:\Windows\system32";
    private const int AllNetworks = 0x7FFFFFFF, Domain = 1, Private = 2, Public = 4, Tcp = 6, Udp = 17;
    private static readonly IReadOnlyList<FirewallRule> Rules = HostFirewall.Rules(PlatformExe, ServerExe, 8391, 5219, 4);
    private static readonly string[] NoNames = [];
    private static readonly string[] BothNames = [HostFirewall.SignInRule, HostFirewall.GamesRule];
    private static readonly string[] GamesOnlyName = [HostFirewall.GamesRule];

    /// <summary>The arguments of a first install, exactly: cmd /d /c, the chain in quotes, each netsh by its full System32 path, joined with &amp;&amp;.</summary>
    private const string FirstInstall =
        $@"/d /c """"C:\Windows\system32\netsh.exe"" advfirewall firewall add rule name=""{HostFirewall.SignInRule}"" dir=in action=allow program=""C:\Amberline Host\app\platform\Amberline.Platform.exe"" protocol=TCP localport=8391 profile=any && ""C:\Windows\system32\netsh.exe"" advfirewall firewall add rule name=""{HostFirewall.GamesRule}"" dir=in action=allow program=""C:\Amberline Host\app\server\Amberline.Server.exe"" protocol=UDP localport=5219-5222 profile=any""";
    private const string AddSignIn =
        $@"advfirewall firewall add rule name=""{HostFirewall.SignInRule}"" dir=in action=allow program=""C:\Amberline Host\app\platform\Amberline.Platform.exe"" protocol=TCP localport=8391 profile=any";
    private const string AddGames =
        $@"advfirewall firewall add rule name=""{HostFirewall.GamesRule}"" dir=in action=allow program=""C:\Amberline Host\app\server\Amberline.Server.exe"" protocol=UDP localport=5219-5222 profile=any";
    private const string DeleteSignIn = $@"advfirewall firewall delete rule name=""{HostFirewall.SignInRule}""";
    private const string DeleteGames = $@"advfirewall firewall delete rule name=""{HostFirewall.GamesRule}""";

    [Check("server.host-firewall-script-exact")]
    public static void ScriptExact()
    {
        var first = HostFirewall.Command(Rules, NoNames, SystemFolder);
        TestAssert.Equal(@"C:\Windows\system32\cmd.exe", first.FileName, "cmd.exe by its full System32 path, never a PATH lookup");
        TestAssert.Equal(FirstInstall, first.Arguments, "a first install: both adds, chained with &&, each netsh by its full path");
        TestAssert.True(first.Arguments.StartsWith("/d /c ", StringComparison.Ordinal), "/d skips AutoRun commands from the registry");
        TestAssert.False(first.Arguments.Contains(" -f", StringComparison.Ordinal) || first.Arguments.Contains(".txt", StringComparison.Ordinal),
            "no script file: netsh is never given -f and no file is named");
        TestAssert.Equal(Chain(DeleteSignIn, AddSignIn, DeleteGames, AddGames), HostFirewall.Command(Rules, BothNames, SystemFolder).Arguments,
            "both rules exist: each delete comes right before its add");
        TestAssert.Equal(Chain(AddSignIn, DeleteGames, AddGames), HostFirewall.Command(Rules, GamesOnlyName, SystemFolder).Arguments,
            "only the games rule exists: only it is deleted");

        TestAssert.True(HostFirewall.Refusal(Rules) is null, "plain program paths are not refused");
        foreach (var (label, folder) in new[]
                 {
                     ("a percent sign", @"C:\Amberline 100%"),
                     ("an exclamation mark", @"C:\Amberline wow!"),
                     ("a caret", @"C:\Amberline a^b"),
                     ("a double quote", "C:\\Amberline \"x\""),
                     ("a control character", "C:\\Amberline\tx"),
                     ("a letter outside plain ASCII", "C:\\Amberline \u00D3"),
                 })
        {
            var refused = HostFirewall.Rules(folder + @"\app\platform\Amberline.Platform.exe", ServerExe, 8391, 5219, 4);
            TestAssert.True(HostFirewall.Refusal(refused) is not null, $"a program path with {label} gets the refusal card, with no prompt");
            TestAssert.Throws<ArgumentException>(() => HostFirewall.Command(refused, NoNames, SystemFolder),
                $"a program path with {label} never reaches the command line");
        }
        TestAssert.Throws<ArgumentException>(() => HostFirewall.Command(
                [new FirewallRule(HostFirewall.SignInRule, PlatformExe, "TCP", "8391 & calc")], NoNames, SystemFolder),
            "a port that is not a number or a range never reaches the command line");
        TestAssert.Throws<ArgumentException>(() => HostFirewall.Command(
                [new FirewallRule(HostFirewall.SignInRule, PlatformExe, "TCP && calc", "8391")], NoNames, SystemFolder),
            "a protocol other than TCP or UDP never reaches the command line");
        TestAssert.Throws<ArgumentException>(() => HostFirewall.Command(Rules, NoNames, "system32"), "the system folder must be a full path");

        TestAssert.Equal("8391", Rules[0].LocalPort, "the sign-in rule covers the public port");
        TestAssert.Equal("TCP", Rules[0].Protocol);
        TestAssert.Equal("5219-5222", Rules[1].LocalPort, "the games rule covers the four game ports");
        TestAssert.Equal("5219", HostFirewall.Rules(PlatformExe, ServerExe, 8391, 5219, 1)[1].LocalPort, "one game port is a single port");
        TestAssert.Throws<ArgumentException>(() => HostFirewall.Rules(@"relative\Amberline.Platform.exe", ServerExe, 8391, 5219, 4),
            "a relative program path is refused");
        TestAssert.Throws<ArgumentOutOfRangeException>(() => HostFirewall.Rules(PlatformExe, ServerExe, 70000, 5219, 4),
            "a sign-in port above 65535 is refused");
        TestAssert.Throws<ArgumentOutOfRangeException>(() => HostFirewall.Rules(PlatformExe, ServerExe, 8391, 65535, 2),
            "game ports past 65535 are refused");
        TestAssert.Throws<ArgumentOutOfRangeException>(() => HostFirewall.Rules(PlatformExe, ServerExe, 8391, 5219, 0),
            "a host with no game is refused");
    }

    [Check("server.host-firewall-rules-judge")]
    public static void RulesJudge()
    {
        var all = Shown(SignIn(), Games(), CoreDns());
        TestAssert.Equal(BothNames, HostFirewall.ExistingNames(Rules, all).ToArray(), "both rules exist");
        TestAssert.Equal(NoNames, HostFirewall.ExistingNames(Rules, Shown(CoreDns())).ToArray(),
            "only another rule: ours do not exist");
        TestAssert.Equal(NoNames, HostFirewall.ExistingNames(Rules, null).ToArray(),
            "unreadable: no delete, so the && chain cannot end early on a missing rule");

        TestAssert.Equal(FirewallState.Allowed, State(Shown(SignIn(), Games(), CoreDns())), "both rules on every network type");
        TestAssert.Equal(FirewallState.OtherFolder, State(Shown(SignIn(program: OtherPlatformExe), Games())), "the sign-in rule names another folder");
        TestAssert.Equal(FirewallState.Blocked, State(Shown(SignIn(), Games(), Block("Old block", true, 1, 0, AllNetworks, Udp, "*", ServerExe))),
            "a block rule for the server beats both allow rules");
        TestAssert.Equal(FirewallState.Allowed, State(Shown(SignIn(), Games(), Block("Switched off", false, 1, 0, AllNetworks, Udp, "*", ServerExe))),
            "a switched-off block rule does not count");
        TestAssert.Equal(FirewallState.SomeNetworks, State(Shown(SignIn(Domain | Private), Games())), "no Public profile: not every network type");
        TestAssert.Equal(FirewallState.SomeNetworks, State(Shown(SignIn(Private | Public), Games())), "no Domain profile: not every network type");
        TestAssert.Equal(FirewallState.Missing, State(Shown(SignIn(enabled: false), Games())), "a switched-off allow rule does not allow");
        TestAssert.Equal(FirewallState.Missing, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 2, 1, AllNetworks, Udp, "5219-5222", ServerExe))),
            "an outbound rule lets no player in");
        TestAssert.Equal(Path.Combine(Environment.ExpandEnvironmentVariables("%SystemRoot%"), "x.exe"),
            Block("x", true, 1, 1, AllNetworks, Tcp, "*", Path.Combine("%SystemRoot%", "x.exe")).Program, "environment variables in a program path are filled in");
        // Batch 684: a games rule on fewer ports is ours, but must be updated (Settings' Games at the same time grew); it was Missing before.
        TestAssert.Equal(FirewallState.OtherPorts, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Udp, "5219", ServerExe))),
            "a games rule on fewer ports must be updated");
        TestAssert.Equal(FirewallState.OtherPorts, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Udp, "5220-5230", ServerExe))),
            "a games rule that misses the first game port must be updated");
        TestAssert.Equal(FirewallState.Allowed, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Udp, "5219-5250", ServerExe))),
            "a games rule left from more games still lets every game in");
        TestAssert.Equal(FirewallState.Allowed, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Udp, "*", ServerExe))),
            "a games rule on any port lets every game in");
        TestAssert.Equal(FirewallState.Missing, State(Shown(SignIn(), Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Tcp, "5219-5222", ServerExe))),
            "a games rule on another protocol is not ours");
        TestAssert.Equal("Windows Firewall's rule must be updated for the new game ports.", HostFirewall.Problem(FirewallState.OtherPorts)?.Message ?? "",
            "the card says the rule must be updated");
        TestAssert.Equal(FirewallState.Missing, State(Shown(CoreDns())), "only another rule");
        TestAssert.Equal(FirewallState.Unreadable, State(null), "the rules could not be read");

        TestAssert.True(HostFirewall.Problem(FirewallState.Allowed) is null, "no card when everything is allowed");
        TestAssert.Equal("A-NET-02", HostFirewall.Problem(FirewallState.Blocked)?.Code ?? "", "a block rule is the firewall problem code");
    }

    /// <summary>The real read-back, on Windows only: the built-in rules are read whatever the display language is. It changes nothing.</summary>
    [Check("server.host-firewall-rules-read")]
    public static void RulesRead()
    {
        var shown = HostFirewall.ReadRulesAsync().GetAwaiter().GetResult();
        if (!OperatingSystem.IsWindows())
        {
            TestAssert.True(shown is null, "no Windows Firewall to read");
            return;
        }
        TestAssert.True(shown is { Count: > 0 }, "Windows Firewall's rules are read");
        TestAssert.True(shown!.Any(rule => rule.Enabled && rule.Inbound && rule.Allows && rule.Profiles != 0), "an enabled inbound allow is among them");
        TestAssert.True(shown!.Any(rule => rule.Program.Length > 0) && shown!.Any(rule => rule.Protocol == Udp && rule.LocalPorts.Length > 0),
            "programs, protocols and ports are read");
    }

    private static FirewallState State(IReadOnlyList<ShownRule>? shown) => HostFirewall.Evaluate(Rules, shown);

    /// <summary>The arguments the checks expect for these steps: cmd /d /c, the chain in quotes, each netsh by its full path, joined with &amp;&amp;.</summary>
    private static string Chain(params string[] steps) =>
        "/d /c \"" + string.Join(" && ", steps.Select(step => "\"C:\\Windows\\system32\\netsh.exe\" " + step)) + "\"";

    private static IReadOnlyList<ShownRule> Shown(params ShownRule[] rules) => rules;

    /// <summary>One rule from the values Windows gives: direction 1 in and 2 out, action 1 allow and 0 block.</summary>
    private static ShownRule Block(string name, bool enabled, int direction, int action, int profiles, int protocol, string localPorts, string program) =>
        ShownRule.FromWindows(name, enabled, direction, action, profiles, protocol, localPorts, program);

    private static ShownRule SignIn(int profiles = AllNetworks, bool enabled = true, string program = PlatformExe) =>
        Block(HostFirewall.SignInRule, enabled, 1, 1, profiles, Tcp, "8391", program);

    private static ShownRule Games(string program = ServerExe) =>
        Block(HostFirewall.GamesRule, true, 1, 1, AllNetworks, Udp, "5219-5222", program);

    /// <summary>A built-in rule of Windows, named in its display language.</summary>
    private static ShownRule CoreDns() =>
        ShownRule.FromWindows("Rede Principal - DNS (UDP-Sa\u00EDda)", true, 2, 1, AllNetworks, Udp, "*", null);
}
