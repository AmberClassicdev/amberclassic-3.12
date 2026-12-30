"""Lit et complète une banque d'événements FMOD du jeu (.fev, FEV1, version 0x400000).

    python3 -I fev.py <source.fev> <cible.fev> <sortie.fev> <règles.json>

Copie des groupes d'événements d'un .fev vers un autre, avec leurs définitions de sons et leurs banques (.fsb).
Règles : {"parent": "/Spells", "groupes": {"NomSource": "NomCible"}}. Un groupe déjà présent dans la cible est refusé.
Option "banque": {"nom": ..., "empreinte": 16 caractères hexadécimaux, "ordre": [anciens numéros]} : les sons viennent d'une banque réduite.
Le reste de la cible est rendu octet pour octet ; les compteurs de l'en-tête sont recalculés et contrôlés sur les deux fichiers d'abord.
"""
import json, re, struct, sys
from collections import Counter


class Flux:
    def __init__(s, b): s.b, s.p = b, 0
    def u(s): s.p += 4; return struct.unpack_from('<I', s.b, s.p - 4)[0]
    def h(s): s.p += 2; return struct.unpack_from('<H', s.b, s.p - 2)[0]
    def t(s):
        n = s.u()
        if n > 400: raise ValueError('texte de %d octets à %x' % (n, s.p))
        s.p += n
        return s.b[s.p - n:s.p - 1].decode('latin-1') if n else ''


def texte(s): return struct.pack('<I', len(s) + 1) + s.encode('latin-1') + b'\0'


class Fev:
    """Position des parties du fichier ; .c recompte ce que l'en-tête annonce (numéro du compteur -> valeur)."""
    def __init__(s, b):
        s.b, s.c = b, Counter()
        r = s.r = Flux(b)
        if b[:8] != b'FEV1\0\0\x40\0': raise ValueError('version inconnue')
        r.p = 8; s.tailles = r.u(), r.u()
        s.entete = [(r.u(), r.u()) for _ in range(r.u())]
        s.nom = r.t(); s.c[0] = 1; s.c[19] = len(s.nom) + 1
        s.p_banques = r.p; s.banques = []
        for _ in range(r.u()):
            d = r.p; r.p += 16; n = s.txt(20); s.c[1] += 1; s.banques.append((n, b[d:r.p]))
        s.p_categories = r.p; s.categories = []; s.categorie('')
        s.p_groupes = r.p; s.groupes = {}; s.sons = []
        for _ in range(r.u()): s.groupe('')
        s.p_proprietes = r.p
        n = r.u(); s.proprietes = [b[r.p + 70 * i:r.p + 70 * i + 70] for i in range(n)]; r.p += 70 * n
        s.p_definitions = r.p; s.definitions = [s.definition() for _ in range(r.u())]
        s.p_fin = r.p
        for k, v in s.entete:
            if s.c[k] != v: raise ValueError('compteur %d : %d lu, %d annoncé' % (k, s.c[k], v))

    def txt(s, k):
        t = s.r.t()
        if t: s.c[k] += len(t) + 1
        return t

    def categorie(s, chemin):
        r = s.r; n = s.txt(21); s.c[2] += 1; s.categories.append(chemin + n); r.p += 16
        for _ in range(r.u()): s.categorie(chemin + n + '/')

    def groupe(s, chemin):
        r = s.r; debut = r.p; avant = Counter(s.c); nom = s.txt(22); s.c[3] += 1; corps = r.p; s.attributs()
        p = r.p; ns, ne = r.u(), r.u(); sons = len(s.sons); evts = []
        for _ in range(ns): s.groupe(chemin + '/' + nom)
        for _ in range(ne): evts.append(s.evenement())
        s.groupes.setdefault(chemin + '/' + nom, dict(debut=debut, corps=corps, nombre=p, fin=r.p, sous=ns, evenements=evts, sons=s.sons[sons:], compte=s.c - avant))

    def attributs(s):
        r = s.r
        for _ in range(r.u()):
            r.t(); k = r.u()
            if k == 2: r.t()
            elif k in (0, 1): r.p += 4
            else: raise ValueError('attribut %d à %x' % (k, r.p))

    def son(s): s.sons.append((s.r.p, s.r.h())); s.r.p += 56; s.c[8] += 1

    def evenement(s):
        r = s.r; genre = r.u(); nom = s.txt(27); guid = r.p; r.p += 148; cats = []
        if genre == 16:
            s.c[10] += 1; r.p += 4; s.son()
        elif genre == 8:
            s.c[11] += 1
            for _ in range(r.u()):
                s.c[9] += 1; r.p += 6; ni, ne = r.h(), r.h()
                for _ in range(ni): s.son()
                for _ in range(ne):
                    s.c[6] += 1; r.p += 4; s.txt(26); r.p += 12; n = r.u(); s.c[7] += n; r.p += 12 * n + 8
            for _ in range(r.u()):
                s.c[5] += 1; s.txt(25); r.p += 24; n = r.u(); r.p += 4 * n
            s.attributs()
        else: raise ValueError('événement %d à %x' % (genre, r.p))
        for _ in range(r.u()): cats.append(s.txt(28))
        return dict(nom=nom, guid=guid, categories=cats)

    def definition(s):
        r = s.r; debut = r.p; nom = s.txt(32); s.c[17] += 1; p = r.u(); ondes = []; muets = 0; corps = r.p
        for _ in range(r.u()):
            k = r.u(); r.p += 4
            if k: s.c[15] += 1; muets += 1; continue
            s.c[13] += 1; f = s.txt(30); ondes.append((f, s.txt(31), r.u(), r.u()))
        return dict(nom=nom, propriete=p, ondes=ondes, muets=muets, corps=s.b[corps:r.p])


def reduite(a, banque):
    fiche = a.banques[0][1]
    return banque['nom'], fiche[:8] + bytes.fromhex(banque['empreinte']) + texte(banque['nom'])


def renvoyer(corps, banque):
    """Les sons d'une définition, pris dans la banque réduite au lieu de la grande."""
    r = Flux(corps); sortie = b''; debut = 0
    for _ in range(r.u()):
        k = r.u(); r.p += 4
        if k: continue
        r.t(); sortie += corps[debut:r.p]; r.t(); n = r.u(); debut = r.p; r.p += 4  # la durée suit
        sortie += texte(banque['nom']) + struct.pack('<I', banque['ordre'].index(n))
    return sortie + corps[debut:]


def fusion(source, cible, parent, groupes, banque=None):
    a, c = Fev(source), Fev(cible)
    b = cible; ajout = Counter(); morceaux = b''; defs = {}; props = list(c.proprietes); nouvelles = []; banques = []
    connus = {cible[e['guid']:e['guid'] + 16] for g in c.groupes.values() for e in g['evenements']}
    for vieux, neuf in groupes.items():
        g = a.groupes[parent + '/' + vieux]
        if any(k.lower() == (parent + '/' + neuf).lower() for k in c.groupes): raise ValueError(neuf + ' existe déjà')
        evenements = [e for n, x in a.groupes.items() if (n + '/').startswith(parent + '/' + vieux + '/') for e in x['evenements']]
        for e in evenements:
            for k in e['categories']:
                if not any(x.endswith(k) for x in c.categories): raise ValueError('catégorie absente : ' + k)
        corps = bytearray(source[g['corps']:g['fin']])
        for p, i in g['sons']:
            d = a.definitions[i]
            if i not in defs:
                q = a.proprietes[d['propriete']]
                if q not in props: props.append(q)
                nom = d['nom']
                if any(x['nom'].lower() == nom.lower() for x in c.definitions):
                    nom = re.sub(r'(?i)/' + re.escape(vieux) + '/', lambda m: '/' + neuf.lower() + '/', nom)
                    if nom == d['nom'] or any(x['nom'].lower() == nom.lower() for x in c.definitions): raise ValueError('son déjà présent : ' + nom)
                defs[i] = len(c.definitions) + len(nouvelles)
                nouvelles.append(texte(nom) + struct.pack('<I', props.index(q)) + (renvoyer(d['corps'], banque) if banque else d['corps']))
                ajout[17] += 1; ajout[32] += len(nom) + 1; ajout[13] += len(d['ondes']); ajout[15] += d['muets']
                for f, k, _, _ in d['ondes']:
                    if banque: k = banque['nom']
                    ajout[30] += len(f) + 1; ajout[31] += len(k) + 1
                    if k.lower() not in [x[0].lower() for x in c.banques + banques]:
                        banques.append(reduite(a, banque) if banque else next(x for x in a.banques if x[0].lower() == k.lower())); ajout[1] += 1; ajout[20] += len(k) + 1
            struct.pack_into('<H', corps, p - g['corps'], defs[i])
        for e in evenements:
            if source[e['guid']:e['guid'] + 16] in connus:  # un identifiant d'événement est unique : la cible garde le sien
                p = e['guid'] - g['corps']; corps[p + 12] ^= 0x5A; corps[p + 13] ^= 0xA5
                if bytes(corps[p:p + 16]) in connus: raise ValueError('identifiant déjà pris : ' + vieux + '/' + e['nom'])
        morceaux += texte(neuf) + bytes(corps)
        for k, v in g['compte'].items():
            if k: ajout[k] += v
        ajout[22] += len(neuf) - len(vieux)
    pere = c.groupes[parent]
    entete = b'FEV1\0\0\x40\0'
    # Mémoire que FMOD réserve : trop petite, il refuse le fichier (erreur 44). 64 Ko de plus suffisent pour un personnage, vu dans le vrai client.
    entete += struct.pack('<II', *(x + 65536 for x in c.tailles))
    entete += struct.pack('<I', len(c.entete)) + b''.join(struct.pack('<II', k, v + ajout[k]) for k, v in c.entete) + texte(c.nom)
    sortie = entete + struct.pack('<I', len(c.banques) + len(banques)) + b[c.p_banques + 4:c.p_categories] + b''.join(x[1] for x in banques)
    sortie += b[c.p_categories:pere['nombre']] + struct.pack('<I', pere['sous'] + len(groupes))
    # Les sous-groupes viennent avant les événements du parent.
    fils = [g for k, g in c.groupes.items() if k.startswith(parent + '/') and k.count('/') == parent.count('/') + 1]
    p = max(g['fin'] for g in fils)
    sortie += b[pere['nombre'] + 4:p] + morceaux + b[p:c.p_proprietes]
    sortie += struct.pack('<I', len(props)) + b''.join(props) + struct.pack('<I', len(c.definitions) + len(nouvelles)) + b[c.p_definitions + 4:c.p_fin] + b''.join(nouvelles) + b[c.p_fin:]
    f = Fev(sortie)  # relit tout et contrôle les compteurs
    if f.b[f.p_fin:] != b[c.p_fin:] or set(c.groupes) - set(f.groupes): raise ValueError('fusion incorrecte')
    return sortie, [x[0] for x in banques], ajout


if __name__ == '__main__':
    source, cible, sortie, regles = sys.argv[1:5]
    regles = json.load(open(regles, encoding='utf-8'))
    octets, banques, ajout = fusion(open(source, 'rb').read(), open(cible, 'rb').read(), regles['parent'], regles['groupes'], regles.get('banque'))
    open(sortie, 'wb').write(octets)
    print('banques à ajouter :', ', '.join(banques), '; groupes %d, événements %d, sons %d' % (ajout[3], ajout[10] + ajout[11], ajout[17]))
