"""Construit les paquets de voix du 3.12 (langue-<xx_XX>-312.zip) depuis l'archive publique RADS (archive.org).

    python3 -I voix.py <dossier de travail> <dossier de sortie> [xx_XX ...]

Le dossier de travail reçoit toc2.bin (621 783 296 octets, téléchargé s'il manque). Sans langue citée, les treize sont construites.
Versions : celles de la solution lol_game_client_sln 0.0.0.249, celle du jeu 0.0.0.182. Le texte des seize langues est déjà dans le jeu
et dans le client AIR ; en_AU et en_GB ont exactement les fichiers de voix d'en_US, donc pas de paquet.
Chaque fichier est contrôlé contre la taille et le MD5 de son manifeste. Entrées non compressées, triées et datées du 01/01/1980 :
chaque construction donne les mêmes octets, ceux que LanguagePacks.Line.cs attend. pins.json reçoit taille, SHA-256 et taille dépliée.
Dépendances : pip install numpy requests zstandard ; environ 4 Go de mémoire vive.
"""
import concurrent.futures as cf, hashlib, json, os, sys, zipfile

work, out = sys.argv[1:3]
os.makedirs(work, exist_ok=True)
os.makedirs(out, exist_ok=True)
toc = os.path.join(work, 'toc2.bin')
os.environ['RADS_TOC'] = toc
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import archive, rlsm

TOC_DEBUT, TOC_TAILLE = 257985425113, 621783296
# langue : version, puis fileId du manifeste, de LoL_Audio_<langue>.fev et de VOBank_<langue>.fsb
VOIX = {
    'de_DE': ('0.0.0.149', 0x6A4787C727BC53AE, 0xD3CD40421708DB8B, 0x1DF6558D74A21DA0),
    'el_GR': ('0.0.0.73', 0xC5D58B718241F00A, 0xA756D8110FE98A46, 0x162FB7A754077471),
    'es_AR': ('0.0.0.14', 0xB04C3641241963CC, 0x54042E0E3015BC72, 0x90F846DAC27D957E),
    'es_ES': ('0.0.0.150', 0x22D9F40822E7648A, 0xD9EA9EA4770EEAE6, 0xBFCAED6EEC561A76),
    'es_MX': ('0.0.0.21', 0xB233EC84E79DF46F, 0x413DF7B13137E142, 0x7F3B8056FFEC9513),
    'fr_FR': ('0.0.0.153', 0x14E5D24B5C884112, 0x6096F618CF6A0F6A, 0x2D2E868982CF1ECF),
    'it_IT': ('0.0.0.37', 0x99B6B5E2B66771B4, 0xCB20BA020FD6417E, 0xCF8A85798AAB50D9),
    'ko_KR': ('0.0.0.108', 0xBC94D0F0898A8CAE, 0xCC0B505B52B55349, 0xA5EE5A9126BBCE4C),
    'pl_PL': ('0.0.0.137', 0x7A2D4B9507E47365, 0xDC6F33826411E01B, 0xBED5CE321D715684),
    'pt_BR': ('0.0.0.78', 0xE8C205C6EAC6170C, 0x00C3EF68C583EF2B, 0x9E3BAFEF83244B42),
    'ro_RO': ('0.0.0.89', 0x266B3E544DB97281, 0x4E1823694B078133, 0x00111915EBBF068E),
    'ru_RU': ('0.0.0.48', 0xBADF61D6EEEF1948, 0x37E0EFB196E9CEC7, 0xE3D74DB1CF750D9A),
    'tr_TR': ('0.0.0.67', 0x7A16A0609BBB3D80, 0x310749E827837864, 0x37530589E64E3544),
}


def table():
    if not os.path.exists(toc) or os.path.getsize(toc) != TOC_TAILLE:
        pas = 32 << 20
        debuts = range(TOC_DEBUT, TOC_DEBUT + TOC_TAILLE, pas)
        with cf.ThreadPoolExecutor(6) as ex, open(toc + '.part', 'wb') as f:
            for b in ex.map(lambda d: archive.plage(d, min(pas, TOC_DEBUT + TOC_TAILLE - d)), debuts):
                f.write(b)
        os.replace(toc + '.part', toc)
    return archive.Table()


def contenu(t, fid):
    """Le fichier entier, demandé par groupes de morceaux pour rester sous quelques plages à la fois."""
    ids = archive.liste(archive.morceaux(t, [fid])[fid])
    groupes = [ids[k:k + 64] for k in range(0, len(ids), 64)]
    with cf.ThreadPoolExecutor(4) as ex:
        return b''.join(b''.join(d[i] for i in g) for g, d in zip(groupes, ex.map(lambda g: archive.morceaux(t, g), groupes)))


def paquet(t, langue):
    version, manifeste, fev, fsb = VOIX[langue]
    m = rlsm.parse(archive.fichier(t, manifeste))
    assert m['rel'] == version, (langue, m['rel'])
    ids = {f'LoL_Audio_{langue}.fev': fev, f'VOBank_{langue}.fsb': fsb}
    assert sorted(f['path'].split('/')[-1] for f in m['files']) == sorted(ids), langue
    cible = os.path.join(out, f'langue-{langue}-312.zip')
    with zipfile.ZipFile(cible + '.tmp', 'w', zipfile.ZIP_STORED) as z:
        for f in sorted(m['files'], key=lambda f: f['path']):
            nom = f['path'].split('/')[-1]
            d = contenu(t, ids[nom])
            assert len(d) == f['size'] and hashlib.md5(d).hexdigest() == f['md5'], nom
            info = zipfile.ZipInfo(f'projects/lol_game_client_{langue.lower()}/releases/{version}/DATA/Sounds/FMOD/{nom}', (1980, 1, 1, 0, 0, 0))
            info.create_system = 0
            info.external_attr = 0
            z.writestr(info, d)
    os.replace(cible + '.tmp', cible)
    h = hashlib.sha256()
    with open(cible, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''):
            h.update(b)
    return langue, dict(size=os.path.getsize(cible), sha256=h.hexdigest().upper(), unpacked=sum(f['size'] for f in m['files']))


def main():
    t = table()
    pins = {}
    with cf.ThreadPoolExecutor(3) as ex:
        for r in cf.as_completed([ex.submit(paquet, t, l) for l in sys.argv[3:] or VOIX]):
            langue, pin = r.result()
            pins[langue] = pin
            print(langue, pin, flush=True)
    with open(os.path.join(out, 'pins.json'), 'w') as f:
        json.dump(dict(sorted(pins.items())), f, indent=1)
    print('FIN', len(pins))


if __name__ == '__main__':
    main()
