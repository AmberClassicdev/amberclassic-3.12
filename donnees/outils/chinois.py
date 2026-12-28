"""Construit les deux paquets chinois du 3.12 (langue-zh_CN-312.zip, langue-zh_TW-312.zip) depuis l'archive publique RADS (archive.org).

    python3 -I chinois.py <dossier de travail> <dossier de sortie> [zh_CN|zh_TW ...]

La solution du client 3.12.0.258 n'a pas de chinois. Il vient du serveur de tournoi de Riot (tmnt), solution 0.0.0.96 : jeu 3.12.0.251
(textes et réglages), voix zh_CN 0.0.0.33 et zh_TW 0.0.0.25, et client AIR 0.0.0.90, dont tous les autres fichiers communs sont ceux de
notre AIR. chinois.json donne le fileId de chaque fichier ; ceux que le jeu 3.12.0.258 a déjà (polices, images) n'y sont pas.
Seul changement : dans fontconfig, les quatre clés « _JinxR » deviennent « _JinxRWrapper », le nom qu'elles ont en 3.12.0.258 (même texte
anglais sous les deux noms). Mêmes contrôles, même zip reproductible et mêmes dépendances que voix.py.
"""
import concurrent.futures as cf, hashlib, json, os, re, sys, zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voix
from voix import archive, out, rlsm


def fichiers(t, part):
    m = rlsm.parse(archive.fichier(t, int(part['manifeste'], 16)))
    assert m['rel'] == part['version'], part['projet']
    attendu = {f['path']: f for f in m['files']}

    def lire(chemin):
        d = voix.contenu(t, int(part['fichiers'][chemin], 16))
        f = attendu[chemin]
        assert len(d) == f['size'] and hashlib.md5(d).hexdigest() == f['md5'], chemin
        return chemin, d
    with cf.ThreadPoolExecutor(6) as ex:
        return list(ex.map(lire, part['fichiers']))


def paquet(t, langue, source):
    racine = f'projects/lol_game_client_{langue.lower()}'
    contenu = {}
    for nom, part in source.items():
        dossier = f'{racine}/air' if nom == 'air' else f"{racine}/releases/{source['voix']['version']}"
        for chemin, d in fichiers(t, part):
            if chemin.startswith('DATA/Menu/fontconfig_'):
                d, n = re.subn(rb'^(tr "game_spell_(?:description|displayname|levelup|tooltip)_JinxR)"', rb'\1Wrapper"', d, flags=re.M)
                assert n == 4, (chemin, n)
            contenu[f'{dossier}/{chemin}'] = d
    cible = os.path.join(out, f'langue-{langue}-312.zip')
    with zipfile.ZipFile(cible + '.tmp', 'w', zipfile.ZIP_STORED) as z:
        for chemin in sorted(contenu):
            info = zipfile.ZipInfo(chemin, (1980, 1, 1, 0, 0, 0))
            info.create_system = 0
            info.external_attr = 0
            z.writestr(info, contenu[chemin])
    os.replace(cible + '.tmp', cible)
    h = hashlib.sha256()
    with open(cible, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''):
            h.update(b)
    return dict(size=os.path.getsize(cible), sha256=h.hexdigest().upper(), unpacked=sum(map(len, contenu.values())))


def main():
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'chinois.json'), encoding='utf-8') as f:
        sources = json.load(f)
    t = voix.table()
    pins = {}
    for langue in sys.argv[3:] or sources:
        pins[langue] = paquet(t, langue, sources[langue])
        print(langue, pins[langue], flush=True)
    with open(os.path.join(out, 'pins-chinois.json'), 'w') as f:
        json.dump(pins, f, indent=1)


if __name__ == '__main__':
    main()
