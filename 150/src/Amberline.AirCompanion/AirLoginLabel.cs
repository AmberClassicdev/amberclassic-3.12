using System.Text;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (as on the 1.0.0.150 line; asked for on the 3.12 line on 31 December 2026): the login form's "Remember Username" box is the
/// "stay signed in" switch (<see cref="StaySignedInFile"/>), so before each start the player tool renames it. AIR 3.12 keeps the login form's
/// texts in plain text files read at run time, mod/lgn/locale/login/&lt;locale&gt;/Login2.properties (1.70 had them in SWF bundles); the label is
/// <c>login_checkbox_rememberUsername</c>, read by LoginView alone. Only that value changes, and only where it is still the stock 3.12 text of its
/// locale; every other byte of the file stays as it is. It never stops a start: what it did is one line of the start's log.
/// </summary>
internal static class AirLoginLabel
{
    private const string Key = "login_checkbox_rememberUsername=";

    /// <summary>Per locale: the stock text (read from the shipped 3.12.13_10_08_16_20 files; the Chinese ones from their language packs) and the
    /// new one. The labels are the 1.0.0.150 line's; Italian and Russian, which it did not have, are Reconstruction (no Amber text existed).</summary>
    internal static readonly (string Locale, string Stock, string Label)[] Labels =
    [
        ("de_DE", "Benutzernamen merken", "Angemeldet bleiben"),
        ("el_GR", "Απομνημόνευση χρήστη", "Παραμονή σύνδεσης"),
        ("en_AU", "Remember Username", "Stay signed in"),
        ("en_GB", "Remember Username", "Stay signed in"),
        ("en_US", "Remember Username", "Stay signed in"),
        ("es_AR", "Recordar nombre de usuario", "Mantener sesión iniciada"),
        ("es_ES", "Recordar nombre de usuario", "Mantener sesión iniciada"),
        ("es_MX", "Recordar nombre de usuario", "Mantener sesión iniciada"),
        ("fr_FR", "Mémoriser nom d'utilisateur", "Rester connecté"),
        ("it_IT", "Ricorda il nome utente", "Resta connesso"),
        ("ko_KR", "계정이름 저장", "로그인 상태 유지"),
        ("pl_PL", "Zapamiętaj nazwę użytkownika", "Nie wylogowuj mnie"),
        ("pt_BR", "Lembrar Nome de Usuário", "Manter conectado"),
        ("ro_RO", "Reţine numele de utilizator", "Rămâi conectat"),
        ("ru_RU", "Запомнить пользователя", "Оставаться в сети"),
        ("tr_TR", "Kullanıcı Adını Hatırla", "Oturumu açık tut"),
        ("zh_CN", "记住用户名", "保持登录状态"),
        ("zh_TW", "記住帳號名稱", "保持登入狀態"),
    ];

    internal static string PathOf(string airRoot, string locale) =>
        Path.Combine(airRoot, "mod", "lgn", "locale", "login", locale, "Login2.properties");

    internal static string Apply(string airRoot)
    {
        int changed = 0, ready = 0, other = 0;
        foreach (var (locale, stock, label) in Labels)
        {
            var path = PathOf(airRoot, locale);
            if (!File.Exists(path)) continue;
            try
            {
                var bytes = File.ReadAllBytes(path);
                if (Rewrite(bytes, stock, label) is { } rewritten)
                {
                    var temporary = path + ".amber";
                    File.WriteAllBytes(temporary, rewritten);
                    File.Move(temporary, path, overwrite: true);
                    changed++;
                }
                else if (ValueAt(bytes) is { } value && bytes.AsSpan(value).SequenceEqual(Encoding.UTF8.GetBytes(label))) ready++;
                else other++;
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException) { other++; }
        }
        return $"login label: {changed} changed, {ready} ready, {other} left as they are";
    }

    /// <summary>The file with the label's value replaced; null when its value is not <paramref name="stock"/>.</summary>
    internal static byte[]? Rewrite(byte[] file, string stock, string label) =>
        ValueAt(file) is { } value && file.AsSpan(value).SequenceEqual(Encoding.UTF8.GetBytes(stock))
            ? [.. file[..value.Start], .. Encoding.UTF8.GetBytes(label), .. file[value.End..]] : null;

    /// <summary>Where the label's value is: from its key at the start of a line to the end of that line.</summary>
    private static Range? ValueAt(byte[] file)
    {
        var key = Encoding.ASCII.GetBytes(Key);
        var start = file.AsSpan().StartsWith((ReadOnlySpan<byte>)[0xEF, 0xBB, 0xBF]) ? 3 : 0;
        while (start < file.Length)
        {
            var length = file.AsSpan(start).IndexOf((byte)'\n');
            var end = length < 0 ? file.Length : start + length;
            if (file.AsSpan(start, end - start).StartsWith(key))
                return (start + key.Length)..(end > start + key.Length && file[end - 1] == (byte)'\r' ? end - 1 : end);
            start = end + 1;
        }
        return null;
    }
}
