"""Prépare les fichiers de l'ancienne Karma (celle d'avant le V3.5) pour le client 3.12, sous le nom interne « OldKarma ».

    python3 -I ancienne_karma.py <jeu 0.0.0.154> <dossier de textes> <jeu 3.12> <sortie>

Source : le jeu 0.0.0.154, dernière version publique avant la refonte. Rien n'est copié dans le dépôt : la sortie contient des fichiers du
client. Elle reprend l'arborescence du jeu (DATA/...), plus textes/<langue>.json, les lignes à ajouter à chaque fontconfig.
Dossier de textes : un fontconfig par langue, nommé <langue>.txt, pris dans la dernière version d'avant la refonte (en_US 0.0.0.135,
fr_FR 0.0.0.122, de_DE, es_ES et en_GB 0.0.0.119...). Une langue du 3.12 sans fichier prend celle de REPLI.

Ce qui change de nom : le personnage, et les seuls sorts et effets dont le nom sert encore à la Karma du 3.12 avec un autre contenu.
Les autres gardent leur nom d'origine.
"""
import hashlib, json, os, re, shutil, struct, sys

ANCIEN, NOUVEAU = 'Karma', 'OldKarma'
SORTS = ['KarmaBasicAttack', 'KarmaBasicAttack2', 'KarmaCritAttack', 'KarmaPassive']
NOM = 'Karma (S2)'  # le même dans toutes les langues
REPLI = {'es_AR': 'es_ES', 'es_MX': 'es_ES'}  # sinon l'anglais
IDENTIFIANT = 1043  # 43 est la Karma du 3.12


def cle(texte):
    x = 0
    for c in texte.lower(): x = (ord(c) + 65599 * x) & 0xffffffff
    return x


TAILLES = [(0, 4), (1, 4), (2, 1), (3, 2), (4, 1), (5, 0), (6, 3), (7, 12), (8, 2), (9, 8), (10, 4), (11, 16)]


def textes_inibin(octets, change):
    """La fiche avec chaque texte passé par change(clé, texte) ; tout le reste est rendu octet pour octet."""
    version, _, drapeaux = struct.unpack_from('<BHH', octets)
    assert version == 2, version
    o = 5
    for bit, taille in TAILLES:
        if not drapeaux & (1 << bit): continue
        n, = struct.unpack_from('<H', octets, o)
        o += 2 + 4 * n + ((n + 7) // 8 if bit == 5 else taille * n)
    if not drapeaux & (1 << 12): return octets
    n, = struct.unpack_from('<H', octets, o)
    cles = struct.unpack_from(f'<{n}I', octets, o + 2)
    debuts = struct.unpack_from(f'<{n}H', octets, o + 2 + 4 * n)
    base = o + 2 + 6 * n
    table, positions = bytearray(), []
    for k, d in zip(cles, debuts):
        texte = octets[base + d:octets.index(b'\0', base + d)].decode('latin-1')
        positions.append(len(table))
        table += change(k, texte).encode('latin-1') + b'\0'
    assert len(table) < 65536
    return (struct.pack('<BHH', 2, len(table), drapeaux) + octets[5:o + 2 + 4 * n] + struct.pack(f'<{n}H', *positions) + bytes(table))


def mots_cles(octets):
    """Un effet (.troybin) dont des groupes ne se dessinent que pour l'apparence nommée « Karma » (KeywordsRequired, comparé au
    ChampionSkinName de l'apparence) : ils le font pour « OldKarma », le nom de son apparence de base. Ce sont les éventails qui comptent
    les charges de Mantra (karma_mantraCharge_indicator_01 et _02). Les autres apparences gardent leurs noms et leurs groupes.
    Un effet sans ce mot-clé est rendu tel quel, octet pour octet."""
    textes = []
    textes_inibin(octets, lambda k, t: textes.append((k, t)) or t)
    cles = {cle(f'{groupe}*{mot}') for _, groupe in textes for mot in ('KeywordsRequired', 'KeywordsIncluded', 'KeywordsExcluded')}
    if not any(k in cles and t == ANCIEN for k, t in textes): return octets
    return textes_inibin(octets, lambda k, t: NOUVEAU if k in cles and t == ANCIEN else t)


def chaines_lua(octets):
    """Un script (.luaobj) qui désigne par son nom un sort renommé : la chaîne constante devient le nouveau nom. C'est le cas du BuffName
    de KarmaTranscendence, que le joueur lit dans son fichier (laissé à « KarmaPassive », son infobulle dit « Spell Not Found »).
    Une chaîne Lua 5.1 : le type 4, sa longueur sur quatre octets (zéro final compris), les octets."""
    for nom in SORTS:
        ancienne, nouvelle = (b'\x04' + struct.pack('<I', len(t) + 1) + t.encode('ascii') + b'\0' for t in (nom, 'Old' + nom))
        octets = octets.replace(ancienne, nouvelle)
    return octets


def animations(octets, manifeste, dossier, squelette):
    """Le fichier .blnd avec la table des animations que le 3.12 y attend. Avant, ces noms étaient à part, dans le .manifest.

    En-tête du 3.12 : 0x48 nombre de noms, 0x4C place de la table, 0x50 et 0x54 le squelette ; tout le reste est identique
    (comparé sur la Karma du 0.0.0.155 et du 3.12). Un nom : FNV-1a 32 bits du chemin en minuscules, puis sa place."""
    assert octets[:8] == b'r3d2blnd' and struct.unpack_from('<4I', octets, 0x48) == (0, 0, 0, 0)
    noms = [n for n in manifeste.decode('ascii').split() if not n.lower().endswith('.blnd')]
    assert len(noms) == struct.unpack_from('<I', octets, 0x24)[0] == struct.unpack_from('<I', octets, 0x2C)[0]

    def hachage(texte):
        h = 0x811c9dc5
        for c in texte.encode('ascii'): h = (h ^ c) * 16777619 & 0xffffffff
        return h

    sortie = bytearray(octets) + b'\0' * (-len(octets) % 4)
    table = len(sortie)
    chemins = [f'{dossier}/animations/{n}'.lower() for n in noms] + [f'{dossier}/{squelette}'.lower()]
    sortie += bytes(8 * len(noms))
    places = []
    for c in chemins:
        places.append(len(sortie))
        sortie += c.encode('ascii') + b'\0'
        sortie += b'\0' * (-len(sortie) % 4)
    for i in range(len(noms)):
        struct.pack_into('<2I', sortie, table + 8 * i, hachage(chemins[i]), places[i] - (table + 8 * i + 4))
    struct.pack_into('<4I', sortie, 0x48, len(noms), table - 0x4C, hachage(chemins[-1]), places[-1] - 0x54)
    return bytes(sortie)


def en_boucle(octets, nom):
    """Le .blnd où l'animation nommée se répète. Une animation y est : taille, drapeaux, place, 0x14, 0x1C, nom ; le drapeau 2 la répète.
    Celle de l'ancienne Karma pendant une capture (« Channel ») ne l'avait pas : jouée une fois, elle rendait la pose de repos alors que
    la capture continue. Presque toutes celles du 3.12 l'ont. ÉCART VOULU avec le fichier d'origine."""
    i = octets.index(b'\0' * 3 + nom.encode('ascii') + b'\0') + 3 - 20
    assert struct.unpack_from('<I', octets, i + 4) == (0,) and struct.unpack_from('<2I', octets, i + 12) == (0x14, 0x1C)
    return octets[:i + 4] + struct.pack('<I', 2) + octets[i + 8:]


def lire(chemin):
    with open(chemin, 'rb') as f: return f.read()


def main():
    jeu, textes, client, sortie = sys.argv[1:5]
    source = os.path.join(jeu, 'DATA', 'Characters', ANCIEN)
    actuelle = os.path.join(client, 'DATA', 'Characters', ANCIEN)
    cible = os.path.join(sortie, 'DATA', 'Characters', NOUVEAU)

    def ecrire(relatif, octets):
        p = os.path.join(cible, relatif)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as f: f.write(octets)

    # Effets du même nom que ceux du 3.12, au contenu différent : ils prennent le préfixe du personnage.
    particules = os.path.join(source, 'Skins', 'Base', 'Particles')
    effets = {}
    for f in sorted(os.listdir(particules)):
        autre = os.path.join(actuelle, 'Skins', 'Base', 'Particles', f)
        if f.endswith('.troybin') and os.path.exists(autre) and lire(autre) != lire(os.path.join(particules, f)):
            effets[f[:-8].lower()] = 'old' + f[:-8]
    noms = {s.lower(): 'Old' + s for s in SORTS}
    tous = {**noms, **effets}

    def renomme(k, texte):
        brut = texte.lower()
        if brut in noms: return noms[brut]
        if brut.endswith('.troy') and brut[:-5] in effets: return effets[brut[:-5]] + '.troy'
        if brut.endswith('.lua') and brut[:-4] in noms: return noms[brut[:-4]] + '.lua'
        # Textes du personnage : game_character_..._Karma, game_buff_tooltip_KarmaPassive.
        m = re.fullmatch(r'(game_character_\w+_)Karma', texte)
        if m: return m[1] + NOUVEAU
        m = re.fullmatch(r'(game_(?:buff|spell)_\w+?_)(Karma\w+)', texte)
        if m and m[2].lower() in noms: return m[1] + noms[m[2].lower()]
        if brut == 'karma.manifest': return 'Karma.blnd'  # le 3.12 lit le .blnd, complété par animations()
        return texte

    compte = 0
    for dossier, _, fichiers in os.walk(source):
        for f in fichiers:
            chemin = os.path.join(dossier, f)
            relatif = os.path.relpath(chemin, source)
            racine, ext = os.path.splitext(f)
            if f.endswith(('.filelist', '.manifest')) or relatif.startswith('Scripts'): continue
            octets = lire(chemin)
            nom = f
            if racine.lower() in tous: nom = tous[racine.lower()] + ext
            elif f == 'Karma.inibin' or f == 'Karma.ddf': nom = NOUVEAU + ext
            elif f == 'CharScriptKarma.luaobj': nom = 'CharScript' + NOUVEAU + ext
            elif racine.startswith('KarmaLoadScreen') or relatif.startswith('Recommended'): nom = 'Old' + f
            if ext == '.inibin':
                octets = textes_inibin(octets, renomme)
                if relatif.startswith('Skins'):
                    vieux, neuf = (struct.pack('<i', x * 1000 + int(re.sub(r'\D', '', racine) or 0)) for x in (43, IDENTIFIANT))
                    octets = octets.replace(vieux, neuf) if octets.count(vieux) == 1 else octets
                    octets = textes_inibin(octets, lambda k, t: str(IDENTIFIANT * 1000) if t == '43000' else NOUVEAU if t == ANCIEN else t)
            elif relatif.startswith('Recommended'):
                octets = octets.replace(b'"champion":"Karma"', b'"champion":"OldKarma"')
            elif ext == '.troybin':
                octets = mots_cles(octets)
            elif ext == '.luaobj':
                octets = chaines_lua(octets)
            elif ext == '.blnd':
                octets = animations(octets, lire(os.path.join(dossier, racine + '.manifest')), 'characters/oldkarma/skins/base', racine + '.skl')
                octets = en_boucle(octets, 'Channel')
            ecrire(os.path.join(os.path.dirname(relatif), nom), octets)
            compte += 1

    os.makedirs(os.path.join(sortie, 'textes'), exist_ok=True)
    nombres = {}
    for f in sorted(os.listdir(os.path.join(client, 'DATA', 'Menu'))):
        langue = re.fullmatch(r'fontconfig_([a-z]{2}_[A-Z]{2})\.txt', f)
        if not langue: continue
        langue = langue[1]
        origine = next(p for p in (os.path.join(textes, x + '.txt') for x in (langue, REPLI.get(langue, ''), 'en_US')) if os.path.exists(p))
        lignes = {}
        for k, v in re.findall(r'^tr "([^"]+)" = "(.*)"\s*$', lire(origine).decode('utf-8-sig'), re.M):
            m = re.fullmatch(r'(game_character_(?:skin_)?\w+?_)Karma((?:_\d+)?)', k)
            if m: lignes[m[1] + NOUVEAU + m[2]] = v; continue
            m = re.fullmatch(r'(game_(?:buff|spell)_\w+?_)(Karma\w+)', k)
            if m: lignes[m[1] + noms.get(m[2].lower(), m[2])] = v
        lignes['game_character_displayname_' + NOUVEAU] = NOM
        nombres[langue] = len(lignes)
        with open(os.path.join(sortie, 'textes', langue + '.json'), 'w', encoding='utf-8') as s: json.dump(lignes, s, ensure_ascii=False, indent=1)
    print(compte, 'fichiers', nombres, 'textes ; effets renommés :', ', '.join(sorted(effets.values())))


if __name__ == '__main__': main()
