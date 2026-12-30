"""Lit et assemble une banque de sons FMOD (.fsb, FSB4) du jeu : en-tête de 48 octets, fiches de 80 octets, sons alignés sur 32 octets."""
import struct


def lire(octets):
    """[(nom, fiche, données)] et l'en-tête ; octets peut ne contenir que le début si les données ne servent pas."""
    magie, n, fiches, donnees, version, mode = struct.unpack_from('<4s5I', octets)
    if magie != b'FSB4': raise ValueError('pas une banque FSB4')
    p, d, sons = 48, 48 + fiches, []
    for _ in range(n):
        taille = struct.unpack_from('<H', octets, p)[0]
        fiche = octets[p:p + taille]; octs = struct.unpack_from('<I', fiche, 36)[0]
        sons.append(dict(nom=fiche[2:32].split(b'\0')[0].decode('latin-1'), fiche=fiche, debut=d, taille=octs)); p += taille
        d += octs
        if mode & 0x40: d = d + 31 & ~31  # données alignées
    if not 0 <= 48 + fiches - p < 32: raise ValueError('fiches : %d octets, %d annoncés' % (p - 48, fiches))  # parfois complétées par des zéros
    return dict(version=version, mode=mode, empreinte=octets[24:32], entete=octets[:48], sons=sons, fin=d, attendu=48 + fiches + donnees)


def duree(son):
    """Durée en ms, comme les définitions du .fev la donnent."""
    echantillons = struct.unpack_from('<I', son['fiche'], 32)[0]; hz = struct.unpack_from('<I', son['fiche'], 52)[0]
    return round(echantillons * 1000 / hz)


def assembler(entete, empreinte, sons):
    """sons : [(fiche, données)] ; l'en-tête d'origine donne version, mode et identifiant."""
    fiches = b''.join(f for f, _ in sons); corps = b''
    fiches += b'\0' * (-(48 + len(fiches)) % 32)
    for _, d in sons: corps += d + b'\0' * (-len(d) % 32)
    return struct.pack('<4s3I', b'FSB4', len(sons), len(fiches), len(corps)) + entete[16:24] + empreinte + entete[32:48] + fiches + corps
