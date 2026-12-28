"""Recoupe les notes de patch (texte source du wiki, V1.0.0.151 à V3.12) avec les fiches du 3.12.

    python3 -I recouper.py <dossier des notes .txt> <jeu 3.12> <textes 3.12> <noms-cles.txt> <sortie.tsv>

Pour chaque « passe à Y » d'un champion ou d'un objet, cherche Y dans les fiches et le texte du 3.12.
- trouvée : la suite de valeurs est dans une fiche de ce champion ou de cet objet (ou la valeur isolée dans son texte).
- remplacée ? : non trouvée, mais une note plus récente parle du même sort et du même type de valeur.
- absente : non trouvée. Valeur sans doute gérée par le serveur, exprimée autrement, ou contredite : à voir à la main.
Une valeur isolée courte (« 2 ») trouvée ailleurs dans la fiche est une coïncidence possible : colonne « force ».
"""
import collections, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inibin

NOTES, J, T, NOMS, SORTIE = sys.argv[1:6]
ORDRE = ['V1.0.0.151', 'V1.0.0.152', 'V1.0.0.153', 'V1.0.0.154', 'V3.01', 'V3.02', 'V3.03', 'V3.04', 'V3.5', 'V3.6', 'V3.7', 'V3.8', 'V3.9', 'V3.10', 'V3.10a', 'V3.11', 'V3.12']
nom = {inibin.h(n): n for n in open(NOMS, encoding='utf-8').read().split('\n') if n}


def num(v):
    try: return round(float(v), 4)
    except (TypeError, ValueError): return None


def lire(p):
    r = {}
    for k, v in inibin.load(p).items():
        if isinstance(v, tuple): continue
        x = num(v)
        if x is not None: r[nom.get(k, hex(k))] = x
    return r


tx = {}
for l in open(T, encoding='utf-8', errors='replace'):
    m = re.match(r'tr "([^"]*)" = "(.*)"\s*$', l)
    if m: tx[m[1].lower()] = re.sub(r'<[^>]*>', ' ', m[2])
cle = lambda s: re.sub(r'[^a-z0-9]', '', s.lower())
D = os.path.join(J, 'DATA')
champs = {}
for c in os.listdir(D + '/Characters'):
    if os.path.isdir(f'{D}/Characters/{c}/Recommended'): champs[cle(tx.get('game_character_displayname_' + c.lower(), c))] = c
index = inibin.index(D)
objets = {}
for f in os.listdir(D + '/Items'):
    i = f[:-7]
    if f.endswith('.inibin'): objets.setdefault(cle(re.sub(r'\(.*?\)', '', tx.get('game_item_displayname_' + i, ''))), []).append(i)


def series(d):
    """Suites de valeurs par rang et valeurs isolées d'une fiche."""
    s = collections.defaultdict(dict); u = set()
    for k, v in d.items():
        u.add(v)
        m = re.match(r'(.*?Level|.*?)(\d)(Amount)?$', k)
        if m: s[m[1] + (m[3] or '')][int(m[2])] = v
    return [[x[i] for i in sorted(x) if i > 0] for x in s.values()], u


def donnees(c):
    p = [f'{D}/Characters/{c}/{c}.inibin']; t = ''
    d = lire(p[0]); extra = set()
    # Le wiki donne la valeur au niveau 1 (base + un palier) et la vitesse d'attaque réelle ; la fiche donne la base et un décalage.
    for a, b in (('BaseHP', 'HPPerLevel'), ('BaseMP', 'MPPerLevel'), ('BaseDamage', 'DamagePerLevel'), ('Armor', 'ArmorPerLevel'), ('SpellBlock', 'SpellBlockPerLevel')):
        if d.get('Data*' + a) is not None: extra.add(round(d['Data*' + a] + (d.get('Data*' + b) or 0), 2))
    for a, b in (('BaseStaticHPRegen', 'HPRegenPerLevel'), ('BaseStaticMPRegen', 'MPRegenPerLevel')):
        if d.get('Data*' + a) is not None: extra.add(round(5 * (d['Data*' + a] + (d.get('Data*' + b) or 0)), 2))
    extra.add(round(0.625 / (1 + (d.get('Data*AttackDelayOffsetPercent') or 0)), 3))
    refs = {str(v).lower() for k, v in inibin.load(p[0]).items() if isinstance(v, str)}
    for s, q in index.items():
        if s in refs or f'/characters/{c.lower()}/' in q.lower() or s.startswith(c.lower()): p.append(q)
    S, U = [], set()
    for q in p:
        a, b = series(lire(q)); S += a; U |= b | extra
        n = os.path.basename(q)[:-7].lower()
        t += ' ' + tx.get('game_spell_tooltip_' + n, '') + ' ' + tx.get('game_spell_description_' + n, '')
    t += ' ' + tx.get('game_character_passivedescription_' + c.lower(), '')
    return S, U, t, extra


def valeurs(e):
    """« {{ap|70 to 250}} » -> [70, 115, 160, 205, 250] ; « 100 » -> [100]"""
    e = re.sub(r"'''?", '', e)
    m = re.search(r'\{\{ap\|([^{}]*)\}\}', e)
    if m:
        a = [x for x in m[1].split('|') if '=' not in x]
        if len(a) == 1:
            q = re.match(r'\s*([\d.]+)\s*(?:to|-)\s*([\d.]+)\s*(\d+)?\s*$', a[0])
            if q:
                n = int(q[3] or 5); x, y = float(q[1]), float(q[2])
                return [round(x + (y - x) * i / (n - 1), 4) for i in range(n)]
            a = re.split(r'[/,]', a[0])
        v = [num(x.strip().rstrip('%')) for x in a]
        return v if v and None not in v else None
    e = re.sub(r'\{\{(?:fd|g|as|tt|pp)\|([^{}|]*)[^{}]*\}\}', r'\1', e)
    m = re.match(r'[^\d{]{0,14}?([\d.]+(?:\s*/\s*[\d.]+)+)', e)
    if m: return [num(x.strip()) for x in m[1].split('/')]
    m = re.match(r'[^\d{]{0,14}?(\d+(?:\.\d+)?)', e)
    return [num(m[1])] if m else None


def cherche(v, S, U, t):
    if len(v) == 5 and '3 rangs' not in t:
        f = cherche3(v, S, U, t)
        if f: return f
        return cherche3([v[0], v[2], v[4]], S, U, t)
    return cherche3(v, S, U, t)


def cherche3(v, S, U, t):
    var = [v, [round(x / 100, 4) for x in v], [round(x / 5, 4) for x in v], [-x for x in v], [round(-x / 100, 4) for x in v]]
    if len(v) > 1:
        for w in var:
            for s in S:
                if len(s) >= len(w) and all(abs(a - b) < 0.06 * (1 if abs(b) > 5 else 0.1) for a, b in zip(s, w)): return 'suite'
        if len(set(v)) == 1: return cherche3(v[:1], S, U, t)
        return ''
    x = v[0]
    if any(abs(w[0] - u) < 0.0006 for w in var[:1] + var[1:2] for u in U): return 'isolée'
    if re.search(r'(?<![\d.])' + re.escape(f'{x:g}') + r'(?![\d.])', t): return 'texte'
    if any(abs(x / 5 - u) < 0.0006 for u in U): return 'isolée'
    return ''


TYPES = [('temps de recharge', r'cooldown'), ('coût', r'mana|energy|cost'), ('ratio', r'ratio|ability power\)|\bAP\b|attack damage\)'), ('dégâts', r'damage'), ('portée', r'range|radius'),
         ('durée', r'duration|second'), ('vitesse', r'speed'), ('vie', r'health'), ('armure', r'armor|resist'), ('soin', r'heal'), ('bouclier', r'shield')]
L = []
for p in ORDRE:
    qui = sort = None; carte = ''
    for l in open(os.path.join(NOTES, p + '.txt'), encoding='utf-8'):
        l = l.rstrip()
        if l.startswith('='):
            sort = None
            m = re.search(r'\{\{(ci|ii)\|([^|}]+)', l); qui = (m[1], m[2]) if m else None
            carte = l.strip('= ') if re.search(r'Treeline|Crystal|Abyss|Proving|Dominion|ARAM|Skins', l) else '' if re.match(r'^==+ ?(League|Champ|Item|Summoner|General|Master|Undoc)', l) else carte
            continue
        m = not l.startswith(('*', '|')) and re.match(r"^[;:'<br/>\s]*\{\{(ci|ii)\|([^|}]+)[^}]*\}\}", l)
        if m: qui, sort = (m[1], m[2]), None; continue
        if not l.startswith('*') or not qui: continue
        m = re.match(r'^\*+\s*\{\{ai\|([^|}]+)', l)
        if m: sort = m[1]
        elif re.match(r"^\*\s*(Stats|General|'''?Stats)", l): sort = 'Stats'
        for m in re.finditer(r'(?:increased|reduced|decreased|changed|lowered|raised|adjusted|now|adjusted|is)\s+to\s+(.*?)(?=\s+from\b|\.\s|$)', l):
            v = valeurs(m[1])
            if v: L.append([p, qui[0], qui[1], sort or '', next((t for t, r in TYPES if re.search(r, l.split(' to ')[0], re.I)), 'autre'), carte + ('|total' if re.search(r'(?:otal cost|^\*+\s*Cost)\D*$', l[:m.start()]) else ''), v, re.sub(r'\{\{(?:ap|fd|as|g|ai|ii|ci|pp)\|([^{}]*)\}\}', r'\1', l.strip('* '))])
prix = {}


def total(i):
    """Prix d'achat complet : prix de la fiche plus celui des composants."""
    p = f'{D}/Items/{i}.inibin'
    if i not in prix:
        d = lire(p) if os.path.exists(p) else {}
        prix[i] = (d.get('Data*Price') or 0) + sum(total(str(int(d[f'Data*RecipeItem{n}']))) for n in range(1, 6) if d.get(f'Data*RecipeItem{n}'))
    return prix[i]


cache, out, C = {}, [], collections.Counter()
for i, (p, g, q, s, ty, carte, v, l) in enumerate(L):
    k = cle(q)
    if g == 'ci':
        if k not in champs: st, f = 'nom inconnu', ''
        else:
            if k not in cache: cache[k] = donnees(champs[k])
            *a, ex = cache[k]; f = cherche(v, *a)
            if not f and s == 'Stats' and any(abs(x - v[0]) <= 0.51 for x in ex): f = 'niveau 1 arrondi'
            st = 'trouvée' if f else 'absente'
    else:
        ids = objets.get(k)
        if not ids: st, f = 'objet absent du 3.12', ''
        else:
            f = ''
            for o in ids:
                a = series(lire(f'{D}/Items/{o}.inibin')); f = f or cherche(v, *a, tx.get('game_item_description_' + o, ''))
            st = 'trouvée' if f else 'absente'
    if st == 'absente' and any(M[2] == q and M[3] == s and M[4] == ty and M[0] != p for M in L[i + 1:]): st = 'remplacée ?'
    tot = carte.endswith('|total'); carte = carte.replace('|total', '')
    if g == 'ii' and ids and tot:
        tt = sorted({total(o) for o in ids}); st, f = ('trouvée', 'prix total calculé') if v[0] in tt else (st, f) if st == 'remplacée ?' else ('prix total différent', '/'.join(f'{x:g}' for x in tt))
    C[(g, st)] += 1
    out.append((p, q, s, ty, carte, st, f, ' '.join(f'{x:g}' for x in v), l))
with open(SORTIE, 'w', encoding='utf-8') as o:
    o.write('patch\tchampion ou objet\tsort\ttype\tcarte\tétat\tforce\tvaleur\tnote\n')
    for r in out: o.write('\t'.join(r) + '\n')
for k, n in sorted(C.items()): print(k, n)
