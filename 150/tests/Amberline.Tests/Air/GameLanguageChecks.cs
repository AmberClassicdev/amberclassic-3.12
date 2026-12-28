using Amberline.AirCompanion;

namespace Amberline.Tests;

public static class GameLanguageChecks
{
    private static void Texts(string game, string air, params string[] locales)
    {
        Directory.CreateDirectory(Path.Combine(game, "DATA", "Menu"));
        foreach (var name in locales)
        {
            File.WriteAllText(Path.Combine(game, "DATA", "Menu", $"fontconfig_{name}.txt"), name);
            foreach (var part in new[] { "App", "Game" })
                File.WriteAllText(Path.Combine(Directory.CreateDirectory(Path.Combine(air, "assets", "locale", part)).FullName, $"resources-{name}.swf"), name);
        }
    }

    private static void Voices(string projects, string name, string file)
    {
        var sounds = Directory.CreateDirectory(Path.Combine(projects, "lol_game_client_" + name.ToLowerInvariant(), "releases", "0.0.0.9", "DATA", "Sounds", "FMOD"));
        File.WriteAllText(Path.Combine(sounds.FullName, $"LoL_Audio_{file}.fev"), file);
    }

    /// <summary>
    /// 3.12 line: the packs are the voices of the thirteen languages that have their own, at the releases of the game's solution, and the two Chinese ones
    /// with their texts; each is about 0.4 GB, and its files are stored in the zip as they are.
    /// </summary>
    [Check("air.game-voice-packs-312-pinned")]
    public static void TheLinePinsTheVoicesOfItsOwnSolution()
    {
        TestAssert.Equal("de_DE, el_GR, es_AR, es_ES, es_MX, fr_FR, it_IT, ko_KR, pl_PL, pt_BR, ro_RO, ru_RU, tr_TR, zh_CN, zh_TW",
            string.Join(", ", LanguagePacks.Pins.Keys.Order(StringComparer.Ordinal)));
        TestAssert.Equal(18, GameLanguage.All.Count, "the solution's sixteen languages and the two Chinese ones");
        TestAssert.Equal("en_AU, en_GB, en_US", string.Join(", ", GameLanguage.All.Select(choice => choice.Locale).Where(locale => !LanguagePacks.Pins.ContainsKey(locale)).Order(StringComparer.Ordinal)),
            "the Englishes share the voices of every install");
        foreach (var (locale, pin) in LanguagePacks.Pins)
        {
            TestAssert.True(pin.Sha256.Length == 64 && pin.Sha256.All(char.IsAsciiHexDigit), locale);
            TestAssert.True(pin.Size > pin.Unpacked && pin.Size - pin.Unpacked < (LanguagePacks.CarriesTexts(locale) ? 100_000 : 1024), locale + ": stored files");
        }
        TestAssert.Equal("https://files.amberclassic.dev/312-langues/langue-fr_FR-312.zip", LanguagePacks.AddressOf("fr_FR").AbsoluteUri);
    }

    /// <summary>A pack's zip unpacks whole into the projects folder, beside the English voices; a path that leaves the folder is refused.</summary>
    [Check("air.game-language-pack-unpacked")]
    public static void APackUnpacksWholeBesideTheOtherProjects()
    {
        var temp = Path.Combine(Path.GetTempPath(), "language-pack-" + Guid.NewGuid().ToString("N"));
        var projects = Path.Combine(temp, "game", "projects");
        var game = Path.Combine(projects, "lol_game_client", "releases", "0.0.0.51");
        try
        {
            Directory.CreateDirectory(game);
            Voices(projects, "en_US", "en_US");
            TestAssert.Equal(projects, LanguagePacks.ProjectsFolder(game), "the pack goes beside the other language projects");
            const string fev = "lol_game_client_de_de/releases/0.0.0.149/DATA/Sounds/FMOD/LoL_Audio_de_DE.fev";
            var zip = Path.Combine(temp, "pack.zip");
            using (var archive = System.IO.Compression.ZipFile.Open(zip, System.IO.Compression.ZipArchiveMode.Create))
            {
                using (var entry = archive.CreateEntry("projects/" + fev).Open()) entry.WriteByte(100);
            }
            LanguagePacks.Unpack(zip, projects, CancellationToken.None);
            TestAssert.True(File.Exists(Path.Combine(projects, fev)), "unpacked");
            TestAssert.True(!Directory.Exists(Path.Combine(projects, ".language-staging")), "no staging left");
            var evil = Path.Combine(temp, "evil.zip");
            using (var archive = System.IO.Compression.ZipFile.Open(evil, System.IO.Compression.ZipArchiveMode.Create))
                using (var entry = archive.CreateEntry("projects/../../escape.txt").Open()) entry.WriteByte(1);
            var refused = false;
            try { LanguagePacks.Unpack(evil, projects, CancellationToken.None); } catch (InvalidDataException) { refused = true; }
            TestAssert.True(refused, "a path that leaves the folder is refused");
            TestAssert.True(!File.Exists(Path.Combine(temp, "escape.txt")));
        }
        finally { if (Directory.Exists(temp)) Directory.Delete(temp, recursive: true); }
    }

    /// <summary>
    /// 3.12 line: every language whose texts are in the game and in both of AIR's bundles is offered, without a download; the answer goes to the game's
    /// Data\Cfg\Locale.cfg and to AIR's locale.properties; the next start offers the last answer first; a closed window keeps it; a language whose texts
    /// are gone falls back to English.
    /// </summary>
    [Check("air.game-language-choice")]
    public static void TheStartAsksTheLanguageAndWritesItForTheGameAndAir()
    {
        var temp = Path.Combine(Path.GetTempPath(), "game-language-" + Guid.NewGuid().ToString("N"));
        var game = Path.Combine(temp, "game", "projects", "lol_game_client", "releases", "0.0.0.51");
        var air = Path.Combine(temp, "air");
        var properties = Path.Combine(air, "locale.properties");
        var locale = Path.Combine(game, "DATA", "CFG", "Locale.cfg");
        var before = LanguagePacks.Pins;
        try
        {
            LanguagePacks.Pins = new Dictionary<string, LanguagePacks.Pin>(); // the installed voices only: no pack to download
            Texts(game, air, "en_US", "en_GB", "fr_FR", "es_ES", "de_DE", "pl_PL");
            File.WriteAllText(properties, "host=127.0.0.1\r\nlocale=en_US\r\n");
            File.Delete(Path.Combine(air, "assets", "locale", "Game", "resources-de_DE.swf"));
            File.Delete(Path.Combine(game, "DATA", "Menu", "fontconfig_pl_PL.txt"));

            IReadOnlyList<GameLanguage.Choice>? asked = null;
            GameLanguage.Choice? first = null;
            GameLanguage.Selection? Pick(IReadOnlyList<GameLanguage.Choice> offered, GameLanguage.Selection current, string? answer)
            {
                (asked, first) = (offered, current.Text);
                return answer is null ? null : new(offered.Single(choice => choice.Locale == answer), null);
            }
            TestAssert.Equal("fr_FR", GameLanguage.Apply(game, air, (offered, _, current) => Pick(offered, current, "fr_FR"), _ => { }));
            TestAssert.Equal("en_US", first!.Locale, "a first start offers English first");
            TestAssert.Equal("en_US, en_GB, fr_FR, es_ES", string.Join(", ", asked!.Select(choice => choice.Locale)),
                "de_DE lacks one of AIR's bundles, pl_PL the game's texts");
            TestAssert.True(asked!.All(choice => choice.DownloadBytes == 0), "a text is never downloaded");
            TestAssert.Equal("[General]\r\nLanguageLocaleRegion=fr_FR\r\n", File.ReadAllText(locale), "the game's Locale.cfg, as the launcher wrote it");
            TestAssert.Equal("host=127.0.0.1\r\nlocale=fr_FR\r\n", File.ReadAllText(properties), "AIR's locale line, the others kept");

            TestAssert.Equal("fr_FR", GameLanguage.Apply(game, air, (offered, _, current) => Pick(offered, current, null), _ => { }), "a closed window keeps it");
            TestAssert.Equal("fr_FR", first!.Locale, "the next start offers the last answer first");
            TestAssert.Equal("es_ES", GameLanguage.Apply(game, air, (offered, _, current) => Pick(offered, current, "es_ES"), _ => { }));
            TestAssert.Equal("[General]\r\nLanguageLocaleRegion=es_ES\r\n", File.ReadAllText(locale));

            File.Delete(Path.Combine(game, "DATA", "Menu", "fontconfig_es_ES.txt"));
            TestAssert.Equal("en_US", GameLanguage.Apply(game, air, null, _ => { }), "the picked language's texts are gone: back to English");
            TestAssert.Equal("[General]\r\nLanguageLocaleRegion=en_US\r\n", File.ReadAllText(locale));
            TestAssert.Equal("host=127.0.0.1\r\nlocale=en_US\r\n", File.ReadAllText(properties));
        }
        finally
        {
            LanguagePacks.Pins = before;
            if (Directory.Exists(temp)) Directory.Delete(temp, recursive: true);
        }
    }

    /// <summary>
    /// 3.12 line (owner, 28 December 2026: both Chinese languages): neither the game nor AIR has their files, the pack brings them. It is offered with its
    /// size, a failed download keeps the language, the start places the AIR files that are missing (again in a new AIR copy) and never writes one that is
    /// there, the game gets the texts whatever the voices are, and a project without its AIR files is not taken for installed.
    /// </summary>
    [Check("air.game-language-chinese-pack")]
    public static void AChinesePackBringsItsTexts()
    {
        var temp = Path.Combine(Path.GetTempPath(), "chinese-pack-" + Guid.NewGuid().ToString("N"));
        var projects = Path.Combine(temp, "game", "projects");
        var game = Path.Combine(projects, "lol_game_client", "releases", "0.0.0.51");
        var air = Path.Combine(temp, "air");
        var before = LanguagePacks.Pins;
        try
        {
            Texts(game, air, "en_US", "fr_FR");
            Voices(projects, "en_US", "en_US");
            File.WriteAllText(Path.Combine(air, "locale.properties"), "locale=en_US\r\n");
            LanguagePacks.Pins = new Dictionary<string, LanguagePacks.Pin>();
            TestAssert.Equal("en_US, fr_FR", string.Join(", ", GameLanguage.Offered(game, air).Select(choice => choice.Locale)), "no pack: no Chinese");
            LanguagePacks.Pins = new Dictionary<string, LanguagePacks.Pin> { ["zh_CN"] = new(476_000_000, "00", 476_000_000) };
            TestAssert.Equal("en_US, fr_FR, zh_CN", string.Join(", ", GameLanguage.Offered(game, air).Select(choice => choice.Locale)));
            Voices(projects, "zh_CN", "zh_CN");
            long Size() => GameLanguage.Offered(game, air).Single(choice => choice.Locale == "zh_CN").DownloadBytes;
            TestAssert.True(Size() > 0, "a project without its AIR files is fetched again");
            Directory.Delete(Path.Combine(projects, "lol_game_client_zh_cn"), recursive: true);

            var fetched = 0;
            Func<IReadOnlyList<GameLanguage.Choice>, IReadOnlyList<GameLanguage.Choice>, GameLanguage.Selection, GameLanguage.Selection?> Pick(string? voice) =>
                (texts, voices, _) => new(texts.Single(choice => choice.Locale == "zh_CN"), voices.SingleOrDefault(choice => choice.Locale == voice));
            GameLanguage.Fetch = (_, _) => { fetched++; return false; };
            TestAssert.Equal("en_US", GameLanguage.Apply(game, air, Pick(null), _ => { }), "a failed download keeps the language");
            TestAssert.Equal(1, fetched, "tried once, texts and voices together");
            TestAssert.Equal("locale=en_US\r\n", File.ReadAllText(Path.Combine(air, "locale.properties")));

            var zip = Path.Combine(temp, "pack.zip");
            using (var archive = System.IO.Compression.ZipFile.Open(zip, System.IO.Compression.ZipArchiveMode.Create))
                foreach (var name in new[] { "releases/0.0.0.33/DATA/Menu/fontconfig_zh_CN.txt", "releases/0.0.0.33/DATA/Sounds/FMOD/LoL_Audio_zh_CN.fev",
                             "air/assets/locale/App/resources-zh_CN.swf", "air/assets/locale/Game/resources-zh_CN.swf", "air/css/fonts_zh_CN.swf" })
                    using (var entry = archive.CreateEntry("projects/lol_game_client_zh_cn/" + name).Open()) entry.WriteByte(100);
            GameLanguage.Fetch = (_, _) => { fetched++; LanguagePacks.Unpack(zip, projects, CancellationToken.None); return true; };
            Directory.CreateDirectory(Path.Combine(air, "css"));
            File.WriteAllText(Path.Combine(air, "css", "fonts_zh_CN.swf"), "kept");
            TestAssert.Equal("zh_CN", GameLanguage.Apply(game, air, Pick("en_US"), _ => { }));
            TestAssert.Equal(2, fetched);
            TestAssert.True(File.Exists(Path.Combine(air, "assets", "locale", "App", "resources-zh_CN.swf")) &&
                File.Exists(Path.Combine(air, "assets", "locale", "Game", "resources-zh_CN.swf")), "AIR has its Chinese bundles");
            TestAssert.Equal("kept", File.ReadAllText(Path.Combine(air, "css", "fonts_zh_CN.swf")), "a file already there is not written");
            TestAssert.Equal("locale=zh_CN\r\n", File.ReadAllText(Path.Combine(air, "locale.properties")));
            Amberline.AirCompanion.Program.PrepareGameFolder(Path.Combine(game, "League of Legends.exe"), _ => { });
            TestAssert.True(File.Exists(Path.Combine(game, "DATA", "Menu", "fontconfig_zh_CN.txt")), "the game has the texts, with English voices picked");

            Directory.Delete(air, recursive: true);
            Directory.CreateDirectory(air);
            TestAssert.Equal(0L, Size(), "nothing to download again");
            TestAssert.Equal("zh_CN", GameLanguage.Apply(game, air, null, _ => { }), "a new AIR copy keeps the language");
            TestAssert.True(File.Exists(Path.Combine(air, "css", "fonts_zh_CN.swf")), "and gets the files again");
            TestAssert.Equal(2, fetched);
        }
        finally
        {
            GameLanguage.Fetch = null;
            LanguagePacks.Pins = before;
            if (Directory.Exists(temp)) Directory.Delete(temp, recursive: true);
        }
    }

    /// <summary>
    /// 3.12 line: the voices follow the texts unless another language is picked. The ones that are not there are fetched; when the texts' own
    /// cannot be, the game plays the English ones and the next start tries again; when another language cannot be, the voices stay as they were, else
    /// English. A language of their own goes to the game's defaults\Game.cfg, [Hacks]
    /// OverrideAudioLocalization, and nowhere else; "same as the text" gives Riot's file back byte for byte. The English voices are always deployed, as
    /// the game falls back to them.
    /// </summary>
    [Check("air.game-voices-choice")]
    public static void TheVoicesFollowTheTextsOrAnotherLanguage()
    {
        var temp = Path.Combine(Path.GetTempPath(), "game-voices-" + Guid.NewGuid().ToString("N"));
        var projects = Path.Combine(temp, "game", "projects");
        var game = Path.Combine(projects, "lol_game_client", "releases", "0.0.0.51");
        var air = Path.Combine(temp, "air");
        var defaults = Path.Combine(game, "DATA", "CFG", "defaults", "Game.cfg");
        var before = LanguagePacks.Pins;
        try
        {
            byte[] stock = [.. "[HUD]\r\nX = 1\r\n\r\n[Hacks]\r\nMission = Automatic\r\n; caf"u8, 0xE9, .. "\r\n[Replay]\r\nY=2"u8];
            Directory.CreateDirectory(Path.GetDirectoryName(defaults)!);
            File.WriteAllBytes(defaults, stock);
            Texts(game, air, "en_US", "en_GB", "fr_FR", "ko_KR");
            File.WriteAllText(Path.Combine(air, "locale.properties"), "locale=en_US\r\n");
            Voices(projects, "en_US", "en_US");
            LanguagePacks.Pins = new Dictionary<string, LanguagePacks.Pin> { ["fr_FR"] = new(414_158_539, "00", 1), ["ko_KR"] = new(1, "00", 1) };
            string? offeredVoices = null, firstVoices = null;
            Func<IReadOnlyList<GameLanguage.Choice>, IReadOnlyList<GameLanguage.Choice>, GameLanguage.Selection, GameLanguage.Selection?> Pick(string text, string? voice) =>
                (texts, voices, current) =>
                {
                    (offeredVoices, firstVoices) = (string.Join(", ", voices.Select(choice => choice.Label)), current.Voices?.Locale);
                    return new(texts.Single(choice => choice.Locale == text), voices.SingleOrDefault(choice => choice.Locale == voice));
                };
            bool Stock() => File.ReadAllBytes(defaults).SequenceEqual(stock);

            var fetched = new List<string>();
            GameLanguage.Fetch = (_, choice) => { fetched.Add(choice.Locale); return false; };
            TestAssert.Equal("en_GB", GameLanguage.Apply(game, air, Pick("en_GB", null), _ => { }));
            TestAssert.Equal("English (United States), Français (download, 0.4 GB), 한국어 (Korean) (download, 0.0 GB)", offeredVoices, "one English, and the sizes to come");
            TestAssert.Equal("", string.Join(",", fetched), "the other Englishes have the English voices: nothing to download");
            TestAssert.True(Stock());
            Amberline.AirCompanion.Program.PrepareGameFolder(Path.Combine(game, "League of Legends.exe"), _ => { });
            TestAssert.True(File.Exists(Path.Combine(game, "DATA", "Sounds", "FMOD", "LoL_Audio_en_US.fev")), "and the game has them to fall back to");

            TestAssert.Equal("fr_FR", GameLanguage.Apply(game, air, Pick("fr_FR", "en_US"), _ => { }), "French texts with the English voices");
            TestAssert.Equal("", string.Join(",", fetched), "download nothing");
            GameLanguage.Apply(game, air, Pick("en_US", null), _ => { });
            TestAssert.True(Stock(), "same as the text: Riot's file again");

            TestAssert.Equal("fr_FR", GameLanguage.Apply(game, air, Pick("fr_FR", null), _ => { }), "a failed download keeps the French texts");
            TestAssert.Equal("fr_FR", string.Join(",", fetched));
            TestAssert.True(Stock(), "and names no voices: the game falls back to the English ones");
            Amberline.AirCompanion.Program.PrepareGameFolder(Path.Combine(game, "League of Legends.exe"), _ => { });
            TestAssert.False(File.Exists(Path.Combine(game, "DATA", "Sounds", "FMOD", "LoL_Audio_fr_FR.fev")), "as the French ones are not there");

            GameLanguage.Fetch = (_, choice) => { fetched.Add(choice.Locale); Voices(projects, choice.Locale, choice.Locale); return true; };
            GameLanguage.Apply(game, air, (_, voices, current) => { firstVoices = current.Voices?.Locale; return current; }, _ => { });
            TestAssert.Equal(null, firstVoices, "the next window opens on the same choice, and its Play alone tries again");
            TestAssert.Equal("fr_FR,fr_FR", string.Join(",", fetched));
            TestAssert.True(Stock());
            GameLanguage.Fetch = (_, _) => false;
            GameLanguage.Apply(game, air, Pick("fr_FR", "ko_KR"), _ => { });
            TestAssert.True(Stock(), "a third language that cannot be downloaded leaves the texts' own voices");

            GameLanguage.Fetch = (_, choice) => { Voices(projects, choice.Locale, choice.Locale); return true; };
            GameLanguage.Apply(game, air, Pick("fr_FR", "ko_KR"), _ => { });
            TestAssert.True(File.ReadAllText(defaults, System.Text.Encoding.Latin1).Contains("[Hacks]\r\nOverrideAudioLocalization=ko_KR\r\nMission = Automatic\r\n"));
            TestAssert.Equal("fr_FR", GameLanguagePack.ResolveLocale(game), "the texts keep their language");
            TestAssert.Equal("locale=fr_FR\r\n", File.ReadAllText(Path.Combine(air, "locale.properties")));
            Amberline.AirCompanion.Program.PrepareGameFolder(Path.Combine(game, "League of Legends.exe"), _ => { });
            TestAssert.True(File.Exists(Path.Combine(game, "DATA", "Sounds", "FMOD", "LoL_Audio_ko_KR.fev")), "the picked voices are in the game");

            TestAssert.Equal("fr_FR", GameLanguage.Apply(game, air, null, _ => { }));
            TestAssert.Equal("ko_KR", GameVoices.Read(game), "nothing asks: the voices are kept");
            GameLanguage.Apply(game, air, Pick("fr_FR", "en_US"), _ => { });
            TestAssert.Equal("ko_KR", firstVoices, "the next start shows the last voices first");
            TestAssert.Equal(1, File.ReadAllText(defaults).Split("OverrideAudioLocalization").Length - 1, "one line only");
        }
        finally
        {
            GameLanguage.Fetch = null;
            LanguagePacks.Pins = before;
            if (Directory.Exists(temp)) Directory.Delete(temp, recursive: true);
        }
    }

    /// <summary>
    /// 1.0.0.150 line: what an install, a host's share and the client zip carry beside the game (FolderMove.LanguageProjects): the game's own language
    /// project first, then every other lol_game_client_&lt;xx_yy&gt; with a release that holds DATA, in the stock layout and beside a loose game folder.
    /// </summary>
    [Check("air.game-language-projects")]
    public static void EveryLanguageProjectBesideTheGameIsCarried()
    {
        var temp = Path.Combine(Path.GetTempPath(), "language-projects-" + Guid.NewGuid().ToString("N"));
        try
        {
            var projects = Path.Combine(temp, "game", "projects");
            var game = Path.Combine(projects, "lol_game_client", "releases", "0.0.0.51");
            Directory.CreateDirectory(Path.Combine(game, "DATA", "CFG"));
            foreach (var (name, data) in new[] { ("lol_game_client_en_us", true), ("lol_game_client_fr_fr", true), ("lol_game_client_ko_kr", true),
                         ("lol_game_client_de_de", false), ("lol_game_client_sln", true), ("notes", true) })
                Directory.CreateDirectory(Path.Combine(projects, name, "releases", "0.0.0.1", data ? "DATA" : "other"));
            TestAssert.Equal("lol_game_client_en_us, lol_game_client_fr_fr, lol_game_client_ko_kr",
                string.Join(", ", FolderMove.LanguageProjects(game).Select(Path.GetFileName)), "the game's own first, then the others with DATA");
            File.WriteAllText(Path.Combine(game, "DATA", "CFG", "Locale.cfg"), "[General]\r\nLanguageLocaleRegion=ko_KR\r\n");
            TestAssert.Equal("lol_game_client_ko_kr, lol_game_client_en_us, lol_game_client_fr_fr",
                string.Join(", ", FolderMove.LanguageProjects(game).Select(Path.GetFileName)), "the picked language is the game's own");

            var loose = Path.Combine(temp, "loose");
            var looseGame = Path.Combine(loose, "game");
            Directory.CreateDirectory(Path.Combine(looseGame, "DATA"));
            Directory.CreateDirectory(Path.Combine(loose, "projects", "lol_game_client_en_us", "releases", "0.0.0.112", "DATA"));
            Directory.CreateDirectory(Path.Combine(loose, "projects", "lol_game_client_es_es", "releases", "0.0.0.95", "DATA"));
            TestAssert.Equal("lol_game_client_en_us, lol_game_client_es_es",
                string.Join(", ", FolderMove.LanguageProjects(looseGame).Select(Path.GetFileName)), "a loose game folder: its parent's projects folder");
        }
        finally { if (Directory.Exists(temp)) Directory.Delete(temp, recursive: true); }
    }
}
