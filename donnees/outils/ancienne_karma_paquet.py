"""Réunit les fichiers de l'ancienne Karma dans un seul zip, que l'appli joueur et le serveur téléchargent (AddedChampionPack.cs).

    python3 -I ancienne_karma_paquet.py <jeu> <sons> <AIR> <originaux du jeu> <originaux de l'AIR> <version> <sortie.zip> [paquets d'avant]

jeu, sons, AIR : les sorties d'ancienne_karma.py, ancienne_karma_sons.py et ancienne_karma_air.py. originaux : un ou plusieurs dossiers du client
3.12 séparés par « : ». Un fichier du paquet qui existe dans les originaux remplace celui-ci ; pack.json garde son empreinte, et celles qu'il avait dans
les paquets d'avant : l'installation ne remplace que ces fichiers-là. La sortie contient des fichiers du client : jamais dans le dépôt.
"""
import hashlib, json, os, sys, zipfile


def lire(p):
    with open(p, 'rb') as f: return f.read()


def fichiers(racines, origines, avant):
    for racine in racines:
        for dossier, sous, noms in os.walk(racine):
            sous.sort()
            for nom in sorted(noms):
                chemin = os.path.join(dossier, nom)
                relatif = os.path.relpath(chemin, racine).replace(os.sep, '/')
                if relatif.startswith('textes/'): continue
                d = lire(chemin)
                fiche = {'path': relatif, 'size': len(d), 'sha256': hashlib.sha256(d).hexdigest().upper()}
                for o in origines:
                    p = os.path.join(o, relatif)
                    if os.path.exists(p): fiche['replaces'] = [hashlib.sha256(lire(p)).hexdigest().upper(), *avant.get(relatif, ())]; break
                yield fiche, d


def main():
    jeu, sons, air, origines_jeu, origines_air, version, sortie = sys.argv[1:8]
    pack, contenu, avant = {'version': version}, [], {}
    for p in sys.argv[8:]:
        with zipfile.ZipFile(p) as z: d = json.loads(z.read('pack.json'))
        for f in d['game'] + d['air']: avant.setdefault(f['path'], []).append(f['sha256'])
    for nom, racines, origines in (('game', (jeu, sons), origines_jeu.split(':')), ('air', (air,), origines_air.split(':'))):
        pack[nom] = []
        for fiche, d in fichiers(racines, origines, avant):
            pack[nom].append(fiche); contenu.append((nom + '/' + fiche['path'], d))
    pack['texts'] = [f[:-5] for f in sorted(os.listdir(os.path.join(jeu, 'textes')))]
    contenu += [(f'texts/{l}.json', lire(os.path.join(jeu, 'textes', l + '.json'))) for l in pack['texts']]
    contenu.append(('pack.json', json.dumps(pack, indent=1).encode()))
    with zipfile.ZipFile(sortie, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for nom, d in contenu:
            i = zipfile.ZipInfo(nom, (2026, 12, 29, 0, 0, 0)); i.compress_type = zipfile.ZIP_DEFLATED; i.external_attr = 0o644 << 16
            z.writestr(i, d)
    d = lire(sortie)
    print(len(contenu), 'fichiers, dont', sum('replaces' in f for n in ('game', 'air') for f in pack[n]), 'remplacés')
    print('taille', len(d), 'sha256', hashlib.sha256(d).hexdigest().upper(), 'décompressé', sum(len(x) for _, x in contenu))


if __name__ == '__main__': main()
