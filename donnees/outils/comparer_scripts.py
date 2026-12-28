"""Compare les scripts .luaobj de deux versions (sorties de scripts.py) et les fichiers des cartes (manifestes).

    python3 -I comparer_scripts.py <s150.json> <s312.json> <manifeste 150> <manifeste 3.12> <dossier de sortie>
"""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rlsm
A, B = (json.load(open(p)) for p in sys.argv[1:3]); S = sys.argv[5]


def cle(p):
    q = p.lower().split('/')
    return '/'.join(q) if q[0] == 'levels' or q[1] in ('scripts', 'buildingblocks', 'globals') else ('items/' if q[1] == 'items' else 'talents/' if q[1] == 'talents' else '') + q[-1]


def plat(v, k=''):
    if isinstance(v, dict):
        for x, y in v.items(): yield from plat(y, f'{k}.{x}' if k else x)
    elif isinstance(v, list):
        if v and all(not isinstance(x, (dict, list)) for x in v): yield k, json.dumps(v)
        else:
            for i, y in enumerate(v): yield from plat(y, f'{k}[{i}]')
    else: yield k, v


a = {cle(k): (k, v) for k, v in A.items()}; b = {cle(k): (k, v) for k, v in B.items()}
C = collections.Counter(); out = []
for k in sorted(set(a) | set(b)):
    z = 'carte/IA' if k.startswith(('levels/', 'data/')) else 'sort/objet/personnage'
    if k not in a or k not in b:
        C[z, 'nouveau' if k in b else 'retiré'] += 1; out.append((z, (b.get(k) or a[k])[0], '', '', '', 'nouveau' if k in b else 'retiré'))
        if z == 'carte/IA' and k in b: out += [(z, b[k][0], x, '', y, 'nouveau') for x, y in plat(b[k][1]['globales'])]
        continue
    x, y = ({q: w for q, w in plat(v[k][1]['globales']) if not q.startswith('PreLoadBuildingBlocks')} for v in (a, b))
    d = [q for q in sorted(set(x) | set(y)) if x.get(q) != y.get(q)]
    C[z, 'modifié' if d else 'identique'] += 1
    out += [(z, b[k][0], q, x.get(q, ''), y.get(q, ''), 'modifié') for q in d]
with open(S + '/scripts-ecarts.tsv', 'w') as o:
    o.write('groupe\tscript\tclé\t150\t3.12\tétat\n')
    for r in out: o.write('\t'.join(str(x).replace('\t', ' ').replace('\n', ' ') for x in r) + '\n')
for k, n in sorted(C.items()): print(k, n)
m = [{f['path'].lower(): f for f in rlsm.parse(open(p, 'rb').read())['files']} for p in sys.argv[3:5]]
with open(S + '/cartes-fichiers.tsv', 'w') as o:
    o.write('fichier\tétat\toctets 150\toctets 3.12\n'); c = collections.Counter()
    for p in sorted(set(m[0]) | set(m[1])):
        if not p.startswith('levels/'): continue
        x, y = m[0].get(p), m[1].get(p)
        e = 'nouveau' if not x else 'retiré' if not y else 'identique' if x['md5'] == y['md5'] else 'modifié'
        c[p.split('/')[1], e] += 1
        if e != 'identique': o.write(f"{(y or x)['path']}\t{e}\t{x['size'] if x else ''}\t{y['size'] if y else ''}\n")
print(sorted(c.items()))
