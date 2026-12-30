"""Ajoute l'ancienne Karma (celle d'avant le V3.5) aux fichiers du client AIR 3.12, sous le nom interne « OldKarma », numéro 1043.

    python3 -I ancienne_karma_air.py <AIR 0.0.0.253> <AIR 3.12> <sortie> [noms.json]

Source : AIR 0.0.0.253, dernière version publique avant la refonte. La sortie ne contient que les fichiers changés ou ajoutés ; ce sont des
fichiers du client, rien n'en est copié dans le dépôt. noms.json donne le nom affiché par langue ({"en_US": "...", "": "par défaut"}).

- assets/swfs/AirGeneratedContent.swf : une ligne de plus dans ChampionGeneratedData.fillChampionData ;
- assets/locale/Game/resources-<langue>.swf : ses textes et ceux de ses apparences ;
- assets/data/gameStats/gameStats_<langue>.sqlite : sa fiche, ses sorts, ses apparences, ses objets conseillés ;
- ses images, ses icônes et sa voix à la sélection, et les images de ses apparences pour la boutique.
Pour en_AU, es_AR et es_MX, absentes de la 0.0.0.253, les textes en_GB et es_ES servent.
En chinois (zh_CN, zh_TW), langues que la 0.0.0.253 n'a pas non plus, ses textes sont en anglais.
"""
import json, os, re, shutil, sqlite3, struct, sys, zlib

ANCIEN, NOUVEAU, IDENTIFIANT = 'Karma', 'OldKarma', 1043
REMPLACE = {'en_AU': 'en_GB', 'es_AR': 'es_ES', 'es_MX': 'es_ES', 'zh_CN': 'en_US', 'zh_TW': 'en_US'}


def u30(v):
    o = bytearray()
    while True:
        o.append(v & 127 | (128 if v > 127 else 0))
        v >>= 7
        if not v: return bytes(o)


class Abc:
    """Une étiquette DoABC, ouverte assez pour ajouter des entiers et des textes, et insérer du code dans une méthode sans saut."""

    def __init__(self, b):
        self.b, self.p = b, 4
        self.entiers = [None] + [self.u() for _ in range(self.u() - 1)]
        self.fin_entiers = self.p
        for _ in range(self.u() - 1): self.u()
        self.fin_uint = self.p
        doubles = max(0, self.u() - 1)
        self.p += 8 * doubles
        self.debut_textes = self.p
        self.textes = ['']
        for _ in range(self.u() - 1):
            n = self.u()
            self.textes.append(b[self.p:self.p + n].decode('utf-8', 'surrogatepass'))
            self.p += n
        self.fin_textes = self.p
        for _ in range(self.u() - 1): self.p += 1; self.u()
        for _ in range(self.u() - 1): self.sauter(self.u())
        self.noms = [None]
        for _ in range(self.u() - 1):
            k = self.o()
            if k in (7, 13): self.u(); self.noms.append(self.textes[self.u()])
            elif k in (9, 14): self.noms.append(self.textes[self.u()]); self.u()
            elif k in (15, 16): self.noms.append(self.textes[self.u()])
            elif k in (17, 18): self.noms.append(None)
            elif k in (27, 28): self.u(); self.noms.append(None)
            elif k == 29: self.u(); self.sauter(self.u()); self.noms.append(None)
            else: raise ValueError(k)
        for _ in range(self.u()):
            n = self.u(); self.sauter(n + 2); f = self.o()
            if f & 8:
                for _ in range(self.u()): self.u(); self.p += 1
            if f & 128: self.sauter(n)
        for _ in range(self.u()): self.u(); self.sauter(2 * self.u())
        n = self.u()
        for _ in range(n):
            self.sauter(2)
            if self.o() & 8: self.u()
            self.sauter(self.u()); self.u(); self.traits()
        for _ in range(n): self.u(); self.traits()
        for _ in range(self.u()): self.u(); self.traits()
        self.corps = []  # (place de max_stack, place de la longueur, début, fin)
        for _ in range(self.u()):
            self.u(); pile = self.p; self.sauter(4); longueur = self.p; t = self.u(); d = self.p
            self.p = d + t; e = self.u(); self.sauter(5 * e); self.traits()
            self.corps.append((pile, longueur, d, d + t, e))
        assert self.p == len(b)

    def o(self): self.p += 1; return self.b[self.p - 1]

    def u(self):
        v = 0
        for s in range(0, 35, 7):
            c = self.o(); v |= (c & 127) << s
            if c < 128: return v
        raise ValueError

    def sauter(self, n):
        for _ in range(n): self.u()

    def traits(self):
        for _ in range(self.u()):
            self.u(); k = self.o(); self.sauter(2)
            if k & 15 in (0, 6) and self.u(): self.p += 1
            if k & 64: self.sauter(self.u())

    def lire(self, p):
        self.p = p
        return self.u(), self.p

    def ecrire(self, entiers, textes, corps, place, retire, code, pile):
        """Le même ABC avec ces entiers et ces textes en fin de table, et code à la place de retire octets dans ce corps."""
        b, (mp, ml, d, f, e) = self.b, corps
        assert not e and d <= place and place + retire <= f
        n, apres = self.lire(4)
        o = bytearray(b[:4]) + u30(n + len(entiers) if entiers or n else n) + b[apres:self.fin_entiers] + b''.join(map(u30, entiers))
        o += b[self.fin_entiers:self.debut_textes]
        n, apres = self.lire(self.debut_textes)
        o += u30(n + len(textes)) + b[apres:self.fin_textes]
        for t in textes: t = t.encode('utf-8'); o += u30(len(t)) + t
        o += b[self.fin_textes:mp]
        n, apres = self.lire(mp)
        o += u30(n + pile) + b[apres:ml] + u30(f - d + len(code) - retire) + b[d:place] + code + b[place + retire:]
        return bytes(o)


def abc_du_swf(swf, voulu):
    """(début et fin de l'ABC, place de la longueur de l'étiquette, corps du fichier, Abc) de l'étiquette dont les textes contiennent voulu."""
    assert swf[:3] == b'CWS'
    c = zlib.decompress(swf[8:])
    p = (5 + 4 * (c[0] >> 3) + 7) // 8 + 4
    while p + 2 <= len(c):
        x, = struct.unpack_from('<H', c, p); p += 2
        code, l, long = x >> 6, x & 63, x & 63 == 63
        if long: l, = struct.unpack_from('<I', c, p); p += 4
        if code == 82 and long and voulu.encode() in c[p:p + l]:
            d = c.index(b'\0', p + 4) + 1
            a = Abc(c[d:p + l])
            if voulu in a.textes: return d, p + l, p - 4, c, a
        p += l
    raise ValueError(voulu)


def refaire(swf, place, neuf):
    d, f, lg, c, _ = place
    c2 = bytearray(c[:d] + neuf + c[f:])
    n, = struct.unpack_from('<I', c, lg)
    struct.pack_into('<I', c2, lg, n + len(neuf) - (f - d))
    return swf[:4] + struct.pack('<I', len(c2) + 8) + zlib.compress(bytes(c2), 9)


def catalogue(swf, apparences):
    place = abc_du_swf(swf, 'SungoddessKarma')
    a = place[4]
    textes, entiers = [], []

    def t(x):
        if x in a.textes: return b'\x2c' + u30(a.textes.index(x))
        if x not in textes: textes.append(x)
        return b'\x2c' + u30(len(a.textes) + textes.index(x))

    def n(x):
        if x < 128: return bytes([0x24, x])
        if x < 32768: return b'\x25' + u30(x)
        entiers.append(x)
        return b'\x2d' + u30(len(a.entiers) + len(entiers) - 1)

    # La ligne de Karma : getlex champions, pushbyte 43, findpropstrict createChampion, pushbyte 43, pushstring Karma.
    debut = b'\x24\x2b\x5d'
    for corps in a.corps:
        for m in re.finditer(re.escape(debut), a.b[corps[2]:corps[3]]):
            p = corps[2] + m.start()
            cree, q = a.lire(p + 3)
            if a.b[q:q + 2] == b'\x24\x2b' and a.b[q + 2] == 0x2c and a.textes[a.lire(q + 3)[0]] == ANCIEN: break
        else: continue
        break
    else: raise ValueError('ligne de Karma introuvable')
    r = p - 2
    while a.b[r] != 0x60 or a.lire(r + 1)[1] != p: r -= 1
    champions = a.b[r:p]
    # Fin de ligne : callproperty createChampion 14, setproperty []. La nouvelle ligne se met juste avant celle de Karma.
    fin = b'\x46' + u30(cree) + bytes([14]) + b'\x61'
    x = a.b.index(fin, q) + len(fin)
    pose = a.b[x - 1:a.lire(x)[1]]
    code = champions + n(IDENTIFIANT) + b'\x5d' + u30(cree) + n(IDENTIFIANT) + t(NOUVEAU) + n(1) + n(7) + n(8) + b'\x2a'
    for icone in ('InnerFlame', 'HeavenlyWave', 'SpiritBond', 'SoulShield', 'Mantra'): code += t(f'Karma{icone}.dds')
    code += t('support') + b'\x56\x01' + b'\x56\x00'
    for i, nom in apparences:
        ident = IDENTIFIANT * 1000 + i
        code += t(str(ident)) + t('skinId') + n(ident) + t('name') + t(nom) + t('skinIndex') + n(i) + b'\x55\x03'
    code += b'\x55' + u30(len(apparences)) + fin[:-1] + pose
    return refaire(swf, place, a.ecrire(entiers, textes, corps, r, 0, code, 0))


def paquet(a, cle):
    """Les couples (clé, valeur) de l'objet que rend getContent, son corps, et la place de newobject."""
    k = a.textes.index(cle)
    for corps in a.corps:
        p, lus = corps[2] + 2, []
        if a.b[corps[2]:p] != b'\xd0\x30': continue
        while a.b[p] == 0x2c:
            x, p = a.lire(p + 1); lus.append(x)
        if k in lus[::2]:
            assert a.b[p] == 0x55 and a.lire(p + 1)[0] * 2 == len(lus)
            return dict(zip(lus[::2], lus[1::2])), corps, p
    raise ValueError(cle)


def textes_swf(ancien, swf, nom):
    for cle, motif in (('champion_name_Karma', r'(champion_\w+_)Karma()'), ('champion_skin_name_Karma_1', r'(champion_skin_\w+?_)Karma(_\d+)')):
        va = abc_du_swf(ancien, cle)[4]
        lus, _, _ = paquet(va, cle)
        place = abc_du_swf(swf, cle)
        a = place[4]
        deja, corps, p = paquet(a, cle)
        neufs, code = [], b''
        for k, v in lus.items():
            m = re.fullmatch(motif, va.textes[k])
            if not m: continue
            valeur = va.textes[v]
            if m[1] == 'champion_name_': valeur = nom or valeur
            for x in (m[1] + NOUVEAU + m[2], valeur):
                code += b'\x2c' + u30(len(a.textes) + len(neufs)); neufs.append(x)
        combien = len(neufs) // 2
        fin = a.lire(p + 1)[1]
        swf = refaire(swf, place, a.ecrire([], neufs, corps, p, fin - p, code + b'\x55' + u30(len(deja) + combien), len(neufs)))
        assert combien, cle
    return swf


def fiche(ancien, neuf, langue, nom):
    va, vb = sqlite3.connect(ancien), sqlite3.connect(neuf)
    colonnes = lambda c, t: [x[1] for x in c.execute(f'pragma table_info({t})')]

    def copie(table, change, suivant):
        ca, cb = colonnes(va, table), colonnes(vb, table)
        cle = 'id' if table == 'champions' else 'championId'
        for ligne in va.execute(f'select * from {table} where {cle}=43 order by id').fetchall():
            d = dict(zip(ca, ligne))
            if suivant: d['id'] = vb.execute(f'select max(id)+1 from {table}').fetchone()[0]
            change(d)
            d = {k: v for k, v in d.items() if k in cb}
            vb.execute(f'insert into {table} ({",".join(chr(34) + k + chr(34) for k in d)}) values ({",".join("?" * len(d))})', list(d.values()))

    def champion(d):
        d.update(id=IDENTIFIANT, name=NOUVEAU, displayName=nom or d['displayName'], tags='support', selectSoundPath=f'{langue}/{NOUVEAU}.mp3')
        for k in ('iconPath', 'portraitPath', 'splashPath'): d[k] = d[k].replace(ANCIEN, NOUVEAU)

    def apparence(d):
        d.update(id=IDENTIFIANT * 1000 + d['rank'], championId=IDENTIFIANT)
        for k in ('portraitPath', 'splashPath'): d[k] = d[k].replace(ANCIEN, NOUVEAU)

    copie('champions', champion, False)
    copie('championSkins', apparence, False)
    for t in ('championAbilities', 'championItems'): copie(t, lambda d: d.update(championId=IDENTIFIANT), True)
    support, = vb.execute("select id from searchTags where name='support'").fetchone()
    vb.execute('insert into championSearchTags select max(id)+1, ?, ? from championSearchTags', (IDENTIFIANT, support))
    vb.commit(); vb.close(); va.close()


def main():
    vieux, air, sortie = sys.argv[1:4]
    noms = json.load(open(sys.argv[4], encoding='utf-8')) if len(sys.argv) > 4 else {}
    lire = lambda *p: open(os.path.join(*p), 'rb').read()

    def ecrire(relatif, octets):
        p = os.path.join(sortie, relatif)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as f: f.write(octets)

    r = 'assets/swfs/AirGeneratedContent.swf'
    ecrire(r, catalogue(lire(air, r), [(1, 'SungoddessKarma'), (2, 'GeishaKarma')]))
    langues = sorted(re.search(r'-(\w+)\.swf', f)[1] for f in os.listdir(os.path.join(air, 'assets/locale/Game')))
    for l in langues:
        v, nom = REMPLACE.get(l, l), noms.get(l, noms.get(''))
        ecrire(f'assets/locale/Game/resources-{l}.swf',
               textes_swf(lire(vieux, f'assets/locale/Game/resources-{v}.swf'), lire(air, f'assets/locale/Game/resources-{l}.swf'), nom))
        base = f'assets/data/gameStats/gameStats_{l}.sqlite'
        ecrire(base, lire(air, base))
        fiche(os.path.join(vieux, f'assets/data/gameStats/gameStats_{v}.sqlite'), os.path.join(sortie, base), l, nom)
        dossier = next((d for d in ('champions', 'Champions') if os.path.isdir(os.path.join(vieux, 'assets/sounds', v, d))), None)
        cible = next((d for d in ('champions', 'Champions') if os.path.isdir(os.path.join(air, 'assets/sounds', l, d))), None)
        if not dossier: v, dossier = 'en_US', 'champions'  # en_GB et en_AU n'y ont pas de voix à eux
        if cible: ecrire(f'assets/sounds/{l}/{cible}/{NOUVEAU}.mp3', lire(vieux, 'assets/sounds', v, dossier, ANCIEN + '.mp3'))
    for d in ('champions', 'abilities'):
        for f in sorted(os.listdir(os.path.join(vieux, 'assets/images', d))):
            if not f.startswith(ANCIEN): continue
            neuf = f.replace(ANCIEN, NOUVEAU, 1) if d == 'champions' else f
            assert not os.path.exists(os.path.join(air, 'assets/images', d, neuf)), neuf
            ecrire(f'assets/images/{d}/{neuf}', lire(vieux, 'assets/images', d, f))
    for a in (1, 2):  # la boutique ne vend une apparence que si elle a son image
        ecrire(f'assets/storeImages/content/skins/championsskin_{IDENTIFIANT * 1000 + a}.jpg', lire(air, f'assets/storeImages/content/skins/championsskin_{43000 + a}.jpg'))
    print(len(langues), 'langues', sum(len(f) for _, _, f in os.walk(sortie)), 'fichiers')


if __name__ == '__main__': main()
