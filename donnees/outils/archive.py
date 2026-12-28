"""Récupère les fichiers d'une version du jeu depuis l'archive publique RADS (archive.org).

    python3 -I archive.py <releasemanifest> <index.jsonl> <projet> <dossier de sortie> [--filtre REGEX] [--fils N]

- releasemanifest : le manifeste RLSM de la version (récupéré par son fileId, voir --fichier).
- index.jsonl : les lignes de RADS.json.zstd qui concernent le projet (chemin -> fileId).
- projet : par exemple live/projects/lol_game_client.

    python3 -I archive.py --fichier <fileId> <sortie>

La table des morceaux (toc2.bin) est lue à l'emplacement donné par RADS_TOC (défaut /tmp/pb/toc2.bin).
Chaque fichier est contrôlé contre la taille et le MD5 du manifeste. Une relance reprend où elle s'est arrêtée.
Un décompresseur zstd par fil d'exécution : partagé, il donne des erreurs « Data corruption ».
"""
import argparse, concurrent.futures as cf, hashlib, json, os, re, sys, threading, time
import numpy as np
import requests
import zstandard

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rlsm

URL = 'https://archive.org/download/league-of-legends-legacy-patch-system-conversions/RADS/Bundles/RADS.bundle'
TOC = os.environ.get('RADS_TOC', '/tmp/pb/toc2.bin')
GAP = 256 << 10
MAXR = 32 << 20
LOT = 48 << 20

_local = threading.local()
_final = None
_verrou = threading.Lock()


class Table:
    def __init__(self):
        t = np.fromfile(TOC, dtype=np.dtype([('id', '<u8'), ('u', '<u4'), ('c', '<u4')]))
        off = np.zeros(len(t), dtype=np.int64)
        off[1:] = np.cumsum(t['c'][:-1].astype(np.int64))
        ordre = np.argsort(t['id'], kind='stable')
        self.ids, self.off, self.c, self.u = t['id'][ordre], off[ordre], t['c'][ordre], t['u'][ordre]

    def __call__(self, cid):
        i = np.searchsorted(self.ids, np.uint64(cid))
        if i >= len(self.ids) or self.ids[i] != np.uint64(cid):
            raise KeyError(hex(cid))
        return int(self.off[i]), int(self.c[i]), int(self.u[i])


def adresse(renouveler=False):
    global _final
    with _verrou:
        if _final is None or renouveler:
            _final = requests.head(URL, allow_redirects=True, timeout=60).url
        return _final


def plage(debut, longueur):
    if not hasattr(_local, 's'):
        _local.s = requests.Session()
    for essai in range(8):
        try:
            r = _local.s.get(adresse(essai > 1), headers={'Range': f'bytes={debut}-{debut + longueur - 1}'}, timeout=120)
            if r.status_code == 206 and len(r.content) == longueur:
                return r.content
        except requests.RequestException:
            pass
        time.sleep(1 + 2 * essai)
    raise IOError(f'plage {debut}+{longueur}')


def decompresse(blob, u):
    if not hasattr(_local, 'z'):
        _local.z = zstandard.ZstdDecompressor()
    d = _local.z.decompress(blob, max_output_size=u)
    assert len(d) == u
    return d


def morceaux(table, ids):
    """{identifiant: contenu}, en regroupant les morceaux voisins dans une même requête."""
    pos = sorted((table(i) + (i,)) for i in set(ids))
    res, g = {}, []

    def vider():
        if g:
            d0 = g[0][0]
            blob = plage(d0, max(o + c for o, c, _, _ in g) - d0)
            for o, c, u, i in g:
                res[i] = decompresse(blob[o - d0:o - d0 + c], u)
            g.clear()
    for p in pos:
        if g and (p[0] - (g[-1][0] + g[-1][1]) > GAP or p[0] + p[1] - g[0][0] > MAXR):
            vider()
        g.append(p)
    vider()
    return res


def liste(b):
    return [int.from_bytes(b[k:k + 8], 'little') for k in range(0, len(b), 16)]


def fichier(table, fid):
    ids = liste(morceaux(table, [fid])[fid])
    d = morceaux(table, ids)
    return b''.join(d[i] for i in ids)


def main():
    if sys.argv[1] == '--fichier':
        d = fichier(Table(), int(sys.argv[2], 16))
        open(sys.argv[3], 'wb').write(d)
        print(len(d), hashlib.md5(d).hexdigest())
        return
    a = argparse.ArgumentParser()
    a.add_argument('manifeste'); a.add_argument('index'); a.add_argument('projet'); a.add_argument('sortie')
    a.add_argument('--filtre'); a.add_argument('--fils', type=int, default=12)
    a = a.parse_args()
    idx = {}
    for l in open(a.index, encoding='utf-8'):
        d = json.loads(l)
        idx[d['path'].lower()] = int(d['fileId'], 16)
    m = rlsm.parse(open(a.manifeste, 'rb').read())
    fs = [f for f in m['files'] if not a.filtre or re.search(a.filtre, f['path'], re.I)]
    absents = []
    for f in fs:
        f['fid'] = idx.get(f"{a.projet}/releases/{f['ver']}/files/{f['path']}".lower())
        if f['fid'] is None:
            absents.append(f['path'])
    print('version', m['rel'], 'fichiers', len(fs), 'octets', sum(f['size'] for f in fs), 'absents de l\'index', len(absents), absents[:5], flush=True)

    def bon(f):
        p = os.path.join(a.sortie, f['path'])
        return os.path.exists(p) and os.path.getsize(p) == f['size'] and hashlib.md5(open(p, 'rb').read()).hexdigest() == f['md5']
    todo = [f for f in fs if f['fid'] is not None and not bon(f)]
    print('à faire', len(todo), flush=True)
    if not todo:
        return
    table = Table()
    todo.sort(key=lambda f: table(f['fid'])[0])
    # les listes de morceaux d'abord, par paquets
    listes = {}
    with cf.ThreadPoolExecutor(a.fils) as ex:
        for r in ex.map(lambda k: morceaux(table, [f['fid'] for f in todo[k:k + 400]]), range(0, len(todo), 400)):
            listes.update(r)
    for f in todo:
        f['ids'] = liste(listes[f['fid']])
    todo.sort(key=lambda f: table(f['ids'][0])[0] if f['ids'] else 0)
    lots, cur, t = [], [], 0
    for f in todo:
        if cur and (t + f['size'] > LOT or len(cur) >= 400):
            lots.append(cur); cur, t = [], 0
        cur.append(f); t += f['size']
    lots.append(cur)
    print('lots', len(lots), 'temps', time.process_time(), flush=True)

    def lot(l):
        d = morceaux(table, [i for f in l for i in f['ids']])
        ko = []
        for f in l:
            b = b''.join(d[i] for i in f['ids'])
            if len(b) != f['size'] or hashlib.md5(b).hexdigest() != f['md5']:
                ko.append(f['path'])
            p = os.path.join(a.sortie, f['path'])
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'wb').write(b)
        return len(l), sum(f['size'] for f in l), ko
    n = o = 0; ko = []; t0 = time.time()
    with cf.ThreadPoolExecutor(a.fils) as ex:
        for k, r in enumerate(cf.as_completed([ex.submit(lot, l) for l in lots])):
            r = r.result(); n += r[0]; o += r[1]; ko += r[2]
            if k % 10 == 0 or k == len(lots) - 1:
                print(f'{k + 1}/{len(lots)} lots, {n} fichiers, {o / 1e6:.0f} Mo, {time.time() - t0:.0f} s, ko {len(ko)}', flush=True)
    print('FIN', n, 'ko', ko, 'absents', absents)


if __name__ == '__main__':
    main()
