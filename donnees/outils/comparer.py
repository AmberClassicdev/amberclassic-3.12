"""Compare les données de deux versions du jeu et écrit les relevés (TSV) et les résumés.

    python3 -I comparer.py <jeu 3.12> <textes 3.12> <jeu 150> <textes 150> <noms-cles.txt> <dossier de sortie>

Les relevés contiennent des valeurs du client : ils ne vont pas dans Git.
Une clé absente d'une fiche et une valeur nulle sont comptées à part (colonne « nature » = absente/nulle) : la valeur par défaut
du jeu n'est pas dans la fiche. Une clé dont le nom n'est pas retrouvé garde son empreinte (0x...).
"""
import collections, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inibin

J3, T3, J1, T1, NOMS, S = sys.argv[1:7]
nom = {inibin.h(n): n for n in open(NOMS, encoding='utf-8').read().split('\n') if n}
JEUX = {'312': J3, '150': J1}


def val(v):
    if isinstance(v, bool): return int(v)
    if isinstance(v, tuple): return ' '.join(str(val(x)) for x in v)
    if isinstance(v, str):
        t = v.strip()
        if re.fullmatch(r'[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?', t): return val(float(t))
        if t.lower() in ('true', 'yes'): return 1
        if t.lower() in ('false', 'no'): return 0
        p = t.split()
        if len(p) > 1 and all(re.fullmatch(r'[-+]?(\d+\.?\d*|\.\d+)', x) for x in p): return ' '.join(str(val(x)) for x in p)
        return t
    if isinstance(v, float):
        v = float(f'{v:.5g}')
        return int(v) if v == int(v) else v
    return v


def lire(p): return {nom.get(k, f'0x{k:08x}'): val(v) for k, v in inibin.load(p).items()}


def textes(p):
    r = {}
    for l in open(p, encoding='utf-8', errors='replace'):
        m = re.match(r'tr "([^"]*)" = "(.*)"\s*$', l)
        if m: r[m[1].lower()] = m[2]
    return r


TX = {'312': textes(T3), '150': textes(T1)}


def propre(t):
    t = re.sub(r'<br\s*/?>', ' / ', t or '', flags=re.I); t = re.sub(r'<[^>]*>', '', t)
    return re.sub(r'\s+', ' ', t).strip()


COSM = re.compile(r'Icon|Sound|EffectName|Effect$|MissileEffect|Texture|Animation|Tips|Lore|BoneName|\.dds|Particle|HudLevel|HudTeam|TextFlags|CursorChanges|0x10a0151c|DynamicTooltip|DynamicExtended|DisplayName|'
                  r'Description|Data\*Name|Significance|SearchTags|0x202b1bfb|MeshSkin|SelectionHeight|SelectionRadius|HitEffect|AfterEffect|VOEvent|FloatStatic|FloatVarsDecimals|Tooltip|Version$|AlternateName|Level\dDesc|HaveHitBone|UseAnimatorFramerate|SpellTargeter|OffsetTargeting|DrawableType|(Attack|Defense|Magic|Difficulty)Rank|Metadata|Classification|Material|FireworksEnabled|HealthBar|PARColor|Builds\*|Categories\*|MissileTargetHeightAugment', re.I)


def ecarts(a, b):
    """(clé, 150, 3.12, nature) ; a = 150, b = 3.12."""
    out = []
    for k in sorted(set(a) | set(b)):
        x, y = a.get(k), b.get(k)
        if x == y: continue
        n = 'propre à une carte' if re.search(r'\*Map\d+_', k) else 'absente/nulle' if (x in (None, 0, '') and y in (None, 0, '')) else 'présentation' if COSM.search(k) else 'clé non identifiée' if k.startswith('0x') else 'jeu'
        out.append((k, x, y, n))
    return out


def tsv(f, entete, lignes):
    with open(os.path.join(S, f), 'w', encoding='utf-8') as o:
        o.write('\t'.join(entete) + '\n')
        for l in lignes: o.write('\t'.join('' if x is None else str(x).replace('\t', ' ').replace('\n', ' ') for x in l) + '\n')


def fiches(v, *sous):
    """{nom en minuscules: (nom, chemin)}"""
    r = {}
    d = os.path.join(JEUX[v], *sous)
    for f in sorted(os.listdir(d)):
        if f.lower().endswith('.inibin'): r[f[:-7].lower()] = (f[:-7], os.path.join(d, f))
    return r


def personnages(v):
    d = os.path.join(JEUX[v], 'DATA', 'Characters'); r = {}
    for c in sorted(os.listdir(d)):
        p = os.path.join(d, c)
        if os.path.isdir(p):
            for f in os.listdir(p):
                if f.lower() == c.lower() + '.inibin': r[c.lower()] = (c, lire(os.path.join(p, f)))
    return r


def sorts(v):
    r = {}; d = os.path.join(JEUX[v], 'DATA')
    for b, _, fs in os.walk(d):
        if 'spells' not in [x.lower() for x in b.split(os.sep)]: continue
        m = re.search(r'characters[/\\]([^/\\]+)', b, re.I)
        for f in sorted(fs):
            if f.lower().endswith('.inibin'): r.setdefault(f[:-7].lower(), (f[:-7], m and m[1], lire(os.path.join(b, f))))
    return r


res = {}
P = {v: personnages(v) for v in JEUX}
SP = {v: sorts(v) for v in JEUX}
CH = sorted(c for c in P['312'] if os.path.isdir(os.path.join(J3, 'DATA', 'Characters', P['312'][c][0], 'Recommended')))
CH1 = [c for c in CH if c in P['150']]
NEUF = [c for c in CH if c not in P['150']]
res['champions'] = len(CH); res['nouveaux'] = [P['312'][c][0] for c in NEUF]

# champions : toutes les valeurs du 3.12, puis les écarts
STATS = 'BaseHP HPPerLevel BaseMP MPPerLevel BaseStaticHPRegen BaseFactorHPRegen HPRegenPerLevel BaseStaticMPRegen BaseFactorMPRegen MPRegenPerLevel Armor ArmorPerLevel SpellBlock SpellBlockPerLevel BaseDamage DamagePerLevel AttackSpeedPerLevel AttackDelayOffsetPercent AttackDelayCastOffsetPercent AttackRange MoveSpeed CritDamageBonus BaseCritChance PARType GameplayCollisionRadius PathfindingCollisionRadius AcquisitionRange IsMelee championId Spell1 Spell2 Spell3 Spell4 Passive1LuaName CritAttack'.split()
tsv('champions-312.tsv', ['champion', 'nom affiché'] + STATS,
    [[P['312'][c][0], TX['312'].get('game_character_displayname_' + c)] + [P['312'][c][1].get('Data*' + s) for s in STATS] for c in CH])
L = [(P['312'][c][0], *e) for c in CH1 for e in ecarts(P['150'][c][1], P['312'][c][1])]
tsv('champions-ecarts.tsv', ['champion', 'clé', '150', '3.12', 'nature'], L)
res['champions modifiés (jeu)'] = len({l[0] for l in L if l[4] == 'jeu'})
AUT = sorted(c for c in P['312'] if c not in CH)
L = [(P['312'][c][0], *e) for c in AUT if c in P['150'] for e in ecarts(P['150'][c][1], P['312'][c][1])]
tsv('unites-ecarts.tsv', ['unité', 'clé', '150', '3.12', 'nature'], L)
tsv('unites-presence.tsv', ['unité', 'état'], [(P['312'][c][0], 'nouvelle') for c in AUT if c not in P['150']] + [(P['150'][c][0], 'retirée') for c in P['150'] if c not in P['312']])
res['autres unités'] = dict(total=len(AUT), nouvelles=sum(c not in P['150'] for c in AUT), retirées=sum(c not in P['312'] for c in P['150']), modifiées=len({l[0] for l in L if l[4] == 'jeu'}))

# rattachement des sorts : fiche du personnage, dossier du personnage, puis nom
own = {}
for v in JEUX:
    for c, (n, d) in P[v].items():
        for k, x in d.items():
            if re.fullmatch(r'Data\*(Spell\d|ExtraSpell\d+|Passive\d(LuaName|Spell)|CritAttack\d*|ExtraAttack\d+|ExtraCritAttack\d+)', k) and isinstance(x, str) and x:
                own.setdefault(x.lower(), []).append((n, 'fiche'))
for v in JEUX:
    for s, (n, d, _) in SP[v].items():
        if d: own.setdefault(s, []).append((d, 'dossier'))
pre = sorted([(c, P['312'][c][0]) for c in CH], key=lambda x: -len(x[0]))


def proprio(s):
    if s in own:
        o = own[s]; ch = [x for x in o if x[0].lower() in CH] or o
        return ch[0]
    for c, n in pre:
        if s.startswith(c) and len(c) > 2 or s == c: return (n, 'nom (déduit)')
    return ('', '')


# Garen et Karma : un sort renommé est comparé par sa touche
PAIRE = {}
for c in CH1:
    for i in range(1, 5):
        x, y = (str(P[v][c][1].get(f'Data*Spell{i}', '')).lower() for v in ('150', '312'))
        if x != y and x in SP['150'] and y in SP['312'] and y not in SP['150']: PAIRE[y] = x
L, pres = [], []
for s in sorted(set(SP['150']) | set(SP['312'])):
    a, b = SP['150'].get(PAIRE.get(s, s)), SP['312'].get(s); n = (b or a)[0]; o = proprio(s)
    if s in PAIRE: n = f'{n} (ex-{a[0]})'
    if a and b:
        L += [(o[0], o[1], n, *e) for e in ecarts(a[2], b[2])]
    else: pres.append((o[0], o[1], n, 'nouveau' if b else 'retiré'))
L.sort(key=lambda l: (l[0] == '', l[0].lower(), l[2].lower())); pres.sort(key=lambda l: (l[0] == '', l[0].lower(), l[2].lower()))
tsv('sorts-ecarts.tsv', ['champion', 'rattachement', 'sort', 'clé', '150', '3.12', 'nature'], L)
tsv('sorts-presence.tsv', ['champion', 'rattachement', 'sort', 'état'], pres)
res['sorts'] = {'150': len(SP['150']), '312': len(SP['312']), 'communs': len(set(SP['150']) & set(SP['312'])), 'modifiés (jeu)': len({l[2] for l in L if l[6] == 'jeu'}), 'nouveaux': sum(p[3] == 'nouveau' for p in pres), 'retirés': sum(p[3] == 'retiré' for p in pres)}
GS = collections.defaultdict(set)
for l in L:
    if l[6] == 'jeu' and l[0].lower() in CH: GS[l[0].lower()].add(l[2])

# emplacements des sorts qui changent de nom
L = []
for c in CH1:
    for i in range(1, 5):
        x, y = (P[v][c][1].get(f'Data*Spell{i}', '') for v in ('150', '312'))
        if str(x).lower() != str(y).lower(): L.append((P['312'][c][0], 'QWER'[i - 1], x, y))
tsv('sorts-emplacements.tsv', ['champion', 'touche', '150', '3.12'], L); res['touches renommées'] = len(L)

# textes des champions
L = []
for c in CH1:
    vus = set()
    noms = [str(P['312'][c][1].get(f'Data*Spell{i}', '')) for i in range(1, 5)]
    for i, s in enumerate(noms):
        s1 = str(P['150'][c][1].get(f'Data*Spell{i + 1}', ''))
        a, b = (propre(TX[v].get('game_spell_tooltip_' + q.lower())) for v, q in (('150', s1), ('312', s)))
        if a != b: L.append((P['312'][c][0], 'QWER'[i], s, a, b))
    a, b = (propre(TX[v].get('game_character_passivedescription_' + c)) for v in ('150', '312'))
    if a != b: L.append((P['312'][c][0], 'Passif', '', a, b))
tsv('sorts-textes.tsv', ['champion', 'touche', 'sort', 'texte 150', 'texte 3.12'], L)
res['champions au texte modifié'] = len({l[0] for l in L})
L = []
for c in NEUF:
    n, d = P['312'][c]
    L.append((n, 'Passif', d.get('Data*Passive1LuaName'), TX['312'].get('game_character_passivename_' + c), propre(TX['312'].get('game_character_passivedescription_' + c)), ''))
    for i in range(1, 5):
        s = str(d.get(f'Data*Spell{i}', '')); f = SP['312'].get(s.lower())
        L.append((n, 'QWER'[i - 1], s, TX['312'].get('game_spell_displayname_' + s.lower()), propre(TX['312'].get('game_spell_tooltip_' + s.lower())),
                  json.dumps({k.split('*')[-1]: v for k, v in sorted(f[2].items()) if v not in (0, '') and not COSM.search(k)}, ensure_ascii=False) if f else 'fiche absente'))
tsv('nouveaux-champions.tsv', ['champion', 'touche', 'sort', 'nom', 'texte 3.12', 'fiche'], L)

# objets et runes
O = {v: {k: lire(p) for k, (_, p) in fiches(v, 'DATA', 'Items').items()} for v in JEUX}


def rune(d): return '0x3a0c6d46' in d


def nomobj(v, i): return propre(TX[v].get('game_item_displayname_' + i, ''))


for lab, sel in (('objets', lambda d: not rune(d)), ('runes', rune)):
    a = {k: d for k, d in O['150'].items() if sel(d)}; b = {k: d for k, d in O['312'].items() if sel(d)}
    ks = sorted(set(a) | set(b), key=lambda x: (not x.isdigit(), int(x) if x.isdigit() else 0, x))
    L, E, T = [], [], []
    for k in ks:
        e = ecarts(a[k], b[k]) if k in a and k in b else []
        t1, t3 = (propre(TX[v].get('game_item_description_' + k, '')) for v in ('150', '312'))
        etat = 'nouveau' if k not in a else 'retiré' if k not in b else 'valeurs' if any(x[3] == 'jeu' for x in e) else 'texte seul' if t1 != t3 else 'inchangé'
        d = b.get(k, a.get(k)); A = a.get(k, {}); B = b.get(k, {})
        L.append((k, nomobj('150', k), nomobj('312', k), etat, A.get('Data*InStore'), B.get('Data*InStore'), A.get('Data*Price'), B.get('Data*Price'),
                  *(' '.join(str(X[f'Data*RecipeItem{i}']) for i in range(1, 6) if X.get(f'Data*RecipeItem{i}')) for X in (A, B))))
        E += [(k, nomobj('312', k) or nomobj('150', k), *x) for x in e]
        if t1 != t3: T.append((k, nomobj('312', k) or nomobj('150', k), t1, t3))
    tsv(lab + '-liste.tsv', ['id', 'nom 150', 'nom 3.12', 'état', 'en boutique 150', 'en boutique 3.12', 'prix fiche 150', 'prix fiche 3.12', 'recette 150', 'recette 3.12'], L)
    tsv(lab + '-ecarts.tsv', ['id', 'nom', 'clé', '150', '3.12', 'nature'], E)
    tsv(lab + '-textes.tsv', ['id', 'nom', 'texte 150', 'texte 3.12'], T)
    res[lab] = {'150': len(a), '312': len(b), **collections.Counter(l[3] for l in L)}

# maîtrises
M = {v: {k: lire(p) for k, (_, p) in fiches(v, 'DATA', 'Talents').items()} for v in JEUX}
L = []
for k in sorted(set(M['150']) | set(M['312']), key=int):
    r = [k]
    for v in ('150', '312'):
        d = M[v].get(k); r += [propre(TX[v].get('game_mastery_displayname_' + k, '')) if d else '', d.get('SpellData*Ranks') if d else '',
                               ' | '.join(x for x in (propre(TX[v].get(f'game_mastery_level{i}desc_{k}', '')) for i in range(1, 6)) if x) if d else '']
    r.insert(1, 'nouvelle' if k not in M['150'] else 'retirée' if k not in M['312'] else 'inchangée' if r[1:4] == r[4:7] else 'modifiée'); L.append(r)
tsv('maitrises.tsv', ['id', 'état', 'nom 150', 'rangs 150', 'texte 150', 'nom 3.12', 'rangs 3.12', 'texte 3.12'], L)
res['maîtrises'] = {'150': len(M['150']), '312': len(M['312']), **collections.Counter(l[1] for l in L)}

# valeurs propres à une carte, toutes fiches du 3.12
L = []
for b, _, fs in os.walk(os.path.join(J3, 'DATA')):
    for f in sorted(fs):
        if f.lower().endswith('.inibin'):
            d = lire(os.path.join(b, f))
            for k, v in sorted(d.items()):
                m = re.search(r'\*Map(\d+)_(.*)', k)
                if m: L.append((int(m[1]), os.path.relpath(os.path.join(b, f), J3), k.split('*')[0] + '*' + m[2], d.get(k.split('*')[0] + '*' + m[2]), v))
tsv('valeurs-par-carte.tsv', ['carte', 'fiche', 'clé', 'valeur générale', 'valeur sur la carte'], sorted(L))
res['valeurs propres à une carte'] = {f'Map{m}': n for m, n in sorted(collections.Counter(l[0] for l in L).items())}

# globales et cartes
L = []
for g in ('DATA/Globals',) + tuple(f'LEVELS/Map{i}' for i in (1, 8, 10, 12)):
    a, b = ({} if not os.path.isdir(os.path.join(JEUX[v], g)) else fiches(v, *g.split('/')) for v in ('150', '312'))
    for k in sorted(set(a) | set(b)):
        x = lire(a[k][1]) if k in a else {}; y = lire(b[k][1]) if k in b else {}
        for e in ecarts(x, y): L.append((g, (b.get(k) or a[k])[0], 'nouvelle' if k not in a else 'retirée' if k not in b else 'modifiée', *e))
tsv('cartes-ecarts.tsv', ['dossier', 'fiche', 'état de la fiche', 'clé', '150', '3.12', 'nature'], L)
res['cartes'] = {f'{g}/{f} ({e})': n for (g, f, e), n in sorted(collections.Counter((l[0], l[1], l[2]) for l in L if l[6] in ('jeu', 'clé non identifiée')).items())}

# boutique par carte (règle déduite : InStore, et absent de UnpurchasableItemList de la carte ; pas vérifiée dans l'exécutable 3.12)
L = []; HORS = {}
for m in (1, 8, 10, 12):
    d = lire(fiches('312', 'LEVELS', f'Map{m}')['items'][1]); HORS[m] = {str(v) for k, v in d.items() if k.startswith('UnpurchasableItemList*')}
for k, d in sorted(O['312'].items(), key=lambda x: (not x[0].isdigit(), int(x[0]) if x[0].isdigit() else 0)):
    if not rune(d) and d.get('Data*InStore'): L.append((k, nomobj('312', k), *('' if k in HORS[m] else 'oui' for m in (1, 8, 10, 12)), d.get('Data*RequiredChampion')))
tsv('boutique-par-carte.tsv', ['id', 'nom', 'Faille (1)', 'Crystal Scar (8)', 'Twisted Treeline (10)', 'Howling Abyss (12)', 'champion requis'], L)
res['boutique'] = {'en boutique': len(L), **{f'Map{m}': sum(l[2 + i] == 'oui' for l in L) for i, m in enumerate((1, 8, 10, 12))}}

# par champion
tsv('champions-resume.tsv', ['champion', 'état', 'sorts dont une valeur de jeu change', 'liste'], [(P['312'][c][0], 'nouveau' if c in NEUF else 'existant', len(GS[c]), ' '.join(sorted(GS[c]))) for c in CH])
res['champions sans écart de sort'] = [P['312'][c][0] for c in CH1 if not GS[c]]
json.dump(res, open(os.path.join(S, 'resume.json'), 'w'), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
