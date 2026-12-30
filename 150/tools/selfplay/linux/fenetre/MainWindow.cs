using System.Diagnostics;
using System.Text.Json;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Layout;
using Avalonia.Media;
using Avalonia.Threading;

namespace DuelsRobots;

/// <summary>What "duels.sh state" says.</summary>
public sealed record State(bool Running, string? Now, string Last, bool Awake, Series[] Series, Match[] Latest, int Left, double? Pace, int Jobs, int Asked);
public sealed record Series(string Name, string A, string B, int Planned, int Played, string State, int Won, int Lost, int Open, double? Share, double? Margin, string Verdict);
public sealed record Match(string Series, string[] Blue, string[] Purple, bool AIsBlue, bool? Won, double Minutes);

public sealed class MainWindow : Window
{
    private static readonly JsonSerializerOptions Names = new() { PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower };
    private readonly TextBlock _state = Ui.Text("", Brushes.White, 22, true), _note = Ui.Text(), _said = Ui.Text(), _sent = Ui.Text("Un seul fichier avec les scores et les parties. Rien ne part tout seul.", Ui.Soft);
    private readonly Button _start, _stop, _send, _apply;
    private readonly StackPanel _duels = new() { Spacing = 20 }, _latest = new() { Spacing = 12 };
    private readonly NumericUpDown _jobs = new() { Minimum = 0, Maximum = Environment.ProcessorCount, Value = 0, FormatString = "0", Width = 130 };
    private readonly Border _notice;
    private readonly Image _back = new() { Stretch = Stretch.Fill, Opacity = 0.7 }, _splash = new() { Stretch = Stretch.UniformToFill, Width = 620 };
    private readonly DispatcherTimer _timer = new() { Interval = TimeSpan.FromSeconds(5) };
    private readonly Dictionary<Panel, string> _shown = new();
    private bool _reading, _asking, _pictures, _jobsRead;

    public MainWindow()
    {
        Title = "Duels de robots 3.12";
        (Width, Height, MinWidth, MinHeight) = (1080, 780, 800, 560);
        Background = Ui.Back;
        _start = Ui.Press("Démarrer", () => _ = Asked("Démarrage...", "start"), true);
        _stop = Ui.Press("Arrêter", () => _ = Asked("Arrêt en cours, une minute au plus...", "stop"));
        _send = Ui.Press("Préparer le fichier", () => _ = Send());
        _apply = Ui.Press("Appliquer", () => _ = Asked("", "jobs", $"{(int)(_jobs.Value ?? 0)}"));
        _start.IsVisible = _stop.IsVisible = false;
        _state.Text = "Lecture des scores...";

        var hide = Ui.Press("Fermer", () => _notice!.IsVisible = false);
        DockPanel.SetDock(hide, Dock.Right);
        _notice = new Border { IsVisible = false, Background = Ui.Panel, BorderBrush = Ui.Title, BorderThickness = new Thickness(1), CornerRadius = new CornerRadius(4), Padding = new Thickness(14, 8), Child = new DockPanel { Children = { hide, _said } } };

        var words = Ui.Column(8, _state, _note, Ui.Row(_start, _stop));
        (words.Margin, words.MaxWidth, words.HorizontalAlignment) = (new Thickness(20, 18), 620, HorizontalAlignment.Left);
        Canvas.SetRight(_splash, 0);
        Canvas.SetTop(_splash, -20);
        var hero = new Border
        {
            BorderBrush = Ui.Edge, BorderThickness = new Thickness(1), CornerRadius = new CornerRadius(4), ClipToBounds = true, MinHeight = 150,
            Child = new Panel { Children = { new Canvas { ClipToBounds = true, Children = { _splash } }, new Border { Background = Ui.Fade("#FF0A1626", "#400A1626", "#F00A1626", "#F00A1626", true) }, words } },
        };
        var left = Ui.Column(14, Ui.Box(Ui.Heading("Les duels"), _duels),
            Ui.Box(Ui.Heading("Lire un score"), Ui.Text("Bleu : la part des parties gagnées par les robots entraînés. Orange : par les robots actuels du 3.12. Le trait blanc est l'égalité. La zone claire est la marge d'erreur : tant qu'elle touche le trait, rien n'est prouvé.", Ui.Soft, 13)));
        var right = Ui.Column(14, Ui.Box(Ui.Heading("Envoyer les résultats"), _sent, Ui.Row(_send)),
            Ui.Box(Ui.Heading("Dernières parties"), _latest),
            Ui.Box(Ui.Heading("Parties en même temps"), Ui.Row(_jobs, _apply), Ui.Text("0 : choisi selon le PC. Moins il y en a, moins le PC est chargé. Pris en compte au prochain démarrage.", Ui.Soft, 13)));
        var page = Ui.Column(14, _notice, hero, Ui.Halves(left, right, 3, 2));
        (page.Margin, page.MaxWidth) = (new Thickness(20, 16), 1240);
        var name = Ui.Text("Duels de robots 3.12", Ui.Title, 20, true);
        var top = new Border { BorderBrush = Ui.Edge, BorderThickness = new Thickness(0, 0, 0, 1), Background = Ui.Panel, Padding = new Thickness(20, 12), Child = name };
        DockPanel.SetDock(top, Dock.Top);
        Content = new Panel { Children = { _back, new DockPanel { Children = { top, new ScrollViewer { Content = page } } } } };

        _timer.Tick += (_, _) => _ = Refresh();
        Opened += async (_, _) =>
        {
            _timer.Start();
            await Refresh();
            await Task.Run(Pictures.Find);
            _pictures = true;
            _back.Source = Pictures.Backdrop();
            _splash.Source = Pictures.Splash("Ashe");
            _shown.Clear();
            await Refresh();
        };
    }

    private void Say(string text, bool bad = false) =>
        (_said.Text, _said.Foreground, _notice.BorderBrush, _notice.IsVisible) = (text, bad ? Ui.Bad : Ui.Words, bad ? Ui.Bad : Ui.Title, text.Length > 0);

    /// <summary>The window goes on while the answer comes; one thing is asked at a time.</summary>
    private async Task Asked(string meanwhile, params string[] words)
    {
        if (_asking) return;
        Busy(true);
        Say(meanwhile);
        try { Say(await Program.Ask(words)); }
        catch (Exception e) { Say(e.Message, true); }
        Busy(false);
        await Refresh();
    }

    private void Busy(bool on) => (_asking, _start.IsEnabled, _stop.IsEnabled, _send.IsEnabled, _apply.IsEnabled) = (on, !on, !on, !on, !on);

    private async Task Send()
    {
        if (_asking) return;
        Busy(true);
        _sent.Text = "Préparation...";
        try
        {
            var zip = (await Program.Ask("send")).Split('\n').Last();
            _sent.Text = $"Fichier prêt ({Math.Ceiling(new FileInfo(zip).Length / 1048576.0):0} Mo) :\n{zip}\nGlisse-le dans la discussion du projet.";
            try { Process.Start(new ProcessStartInfo("xdg-open") { ArgumentList = { Path.GetDirectoryName(zip)! }, UseShellExecute = false, RedirectStandardError = true, RedirectStandardOutput = true }); }
            catch (System.ComponentModel.Win32Exception) { }   // no file manager: the path is above
        }
        catch (Exception e) { _sent.Text = "Le fichier n'a pas pu être préparé : " + e.Message; }
        Busy(false);
    }

    /// <summary>Drawn again only when what it says has changed.</summary>
    private void Fill(Panel panel, string key, Func<IEnumerable<Control>> content)
    {
        if (_shown.GetValueOrDefault(panel) == key) return;
        _shown[panel] = key;
        panel.Children.Clear();
        panel.Children.AddRange(content());
    }

    private async Task Refresh()
    {
        if (_reading) return;
        _reading = true;
        try { Show(JsonSerializer.Deserialize<State>(await Program.Ask("state"), Names)!); }
        catch (Exception e) { (_state.Text, _state.Foreground, _note.Text) = ("Les scores ne peuvent pas être lus", Ui.Bad, e.Message); }
        finally { _reading = false; }
    }

    private void Show(State s)
    {
        var (played, planned) = (s.Series.Sum(d => d.Played), s.Series.Sum(d => d.Planned));
        var over = s.Series.All(d => d.State == "finie");
        var failed = !s.Running && !over && s.Last.StartsWith("arrêt : ", StringComparison.Ordinal) && !s.Last.EndsWith("demandé", StringComparison.Ordinal);
        (_state.Text, _state.Foreground) = (s.Running ? "Les duels tournent" : over ? "Les duels sont finis" : played > 0 ? "Les duels sont arrêtés" : "Les duels n'ont pas commencé", Brushes.White);
        var note = $"{played} parties jouées sur {planned}.";
        if (s.Running)
            note += s.Pace is > 0 ? $" Environ {s.Pace:0} parties par heure, encore {Time(s.Left / s.Pace.Value)} à ce rythme." : " La vitesse s'affiche après dix minutes.";
        note += s.Running ? "\nTu peux fermer cette fenêtre, les parties continuent." : over ? "\nPrépare le fichier et envoie-le." : failed ? "\n" + char.ToUpperInvariant(s.Last[0]) + s.Last[1..] + "." : "";
        if (!s.Awake) note += "\nLa mise en veille n'est pas bloquée : mets-la sur « jamais » dans les réglages d'énergie.";
        _note.Text = note;
        (_start.IsVisible, _stop.IsVisible) = (!s.Running && !over, s.Running);
        _start.Content = played > 0 ? "Reprendre" : "Démarrer";
        if (!_jobsRead) (_jobs.Value, _jobsRead) = (s.Asked, true);
        Fill(_duels, string.Join('\n', s.Series.Select(d => d.ToString())), () => s.Series.Select(Duel));
        Fill(_latest, $"{_pictures}{string.Join('\n', s.Latest.Select(m => $"{m.Series}{string.Join(' ', m.Blue)}{m.AIsBlue}{m.Won}{m.Minutes}"))}",
            () => s.Latest.Length == 0 ? [Ui.Text("Aucune pour l'instant.", Ui.Soft)] : s.Latest.Select(Game));
    }

    private static string Time(double hours) => hours < 1 ? $"{Math.Max(1, Math.Round(hours * 60)):0} min" : $"{(int)hours} h {(int)(hours % 1 * 60):00}";

    private static Control Duel(Series d)
    {
        var count = new TextBlock { Text = $"{d.State}, {d.Played} sur {d.Planned}", Foreground = d.State == "en cours" ? Ui.Blue : Ui.Soft, FontSize = 13, VerticalAlignment = VerticalAlignment.Center };
        DockPanel.SetDock(count, Dock.Right);
        var parts = new List<Control>
        {
            new DockPanel { Children = { count, Ui.Text(d.A, Brushes.White, 16, true) } },
            Ui.Text("contre " + d.B, Ui.Soft, 13),
            new ProgressBar { Minimum = 0, Maximum = d.Planned, Value = d.Played, Height = 4, MinWidth = 0 },
        };
        if (d.Played > 0)
        {
            if (d.Share is { } share && d.Margin is { } margin)
            {
                parts.Add(new ScoreBar(share, margin) { Margin = new Thickness(0, 6, 0, 0) });
                parts.Add(Ui.Text($"{100 * share:0} % pour les robots entraînés, marge ± {100 * margin:0}", Ui.Blue, 13));
            }
            parts.Add(Ui.Text($"{d.Won} gagnées, {d.Lost} perdues, {d.Open} sans vainqueur", null, 13));
            parts.Add(Ui.Text(d.Verdict, d.Verdict.Contains("plus forts") ? Ui.Good : d.Verdict.Contains("plus faibles") ? Ui.Bad : Ui.Words, 14, true));
        }
        return Ui.Column(6, parts.ToArray());
    }

    /// <summary>Both teams, the trained bots' side in blue as in the score, and who won.</summary>
    private static Control Game(Match m)
    {
        static Control Team(string[] names, bool trained)
        {
            var row = new StackPanel { Orientation = Orientation.Horizontal, Spacing = 3 };
            row.Children.AddRange(names.Select(n => Pictures.Portrait(n, 28, trained ? Ui.First : Ui.Second)));
            return row;
        }
        var (trained, current) = m.AIsBlue ? (m.Blue, m.Purple) : (m.Purple, m.Blue);
        var (words, colour) = m.Won switch { true => ("Gagnée", Ui.Good), false => ("Perdue", Ui.Bad), _ => ("Sans vainqueur", Ui.Soft) };
        return Ui.Column(4, Ui.Row(Ui.Text(words, colour, 13, true), Ui.Text($"{m.Series}, {m.Minutes:0} min", Ui.Soft, 13)), Ui.Row(Team(trained, true), Team(current, false)));
    }
}
