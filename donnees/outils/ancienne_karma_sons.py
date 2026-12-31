"""Prépare les sons et les voix de l'ancienne Karma pour le client 3.12 (dossier DATA/Sounds/FMOD de la sortie).

    RADS_TOC=<toc2.bin> python3 -I ancienne_karma_sons.py <jeu 0.0.0.154> <index> <LoL_Audio.fev 3.12> <dossier des LoL_Audio_<langue>.fev 3.12> <sortie>

index : une ligne par fichier de l'archive publique, « chemin<tab>fileId<tab>taille » (voir archive.py).
Sons des sorts : les groupes d'événements et la banque LoL_SFX_karma du jeu 0.0.0.154, ajoutés au LoL_Audio.fev du 3.12.
Voix : ses 50 phrases d'avant la refonte, lues dans le VOBank de chaque langue sans le télécharger en entier, rangées dans une petite banque
LoL_VO_oldkarma_<langue>.fsb. Les répliques de ses sorts sont montées au volume des autres (0,316 au lieu de 0,2 à 0,251). es_AR et es_MX n'existaient pas : elles prennent es_ES. Le chinois n'est pas dans l'archive : il prend en_US. en_GB et en_AU lisent en_US, comme le reste des voix.
Sortie hors Git : ce sont des fichiers du client.
"""
import json, os, re, shutil, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import archive, fsb
from fev import Fev, fusion

# Dernière version de chaque langue avant la refonte.
VERSIONS = {'en_US': 135, 'de_DE': 119, 'el_GR': 43, 'es_ES': 119, 'fr_FR': 122, 'it_IT': 6, 'ko_KR': 77, 'pl_PL': 106, 'pt_BR': 47,
            'ro_RO': 58, 'ru_RU': 17, 'tr_TR': 37}
REPLI = {'es_AR': 'es_ES', 'es_MX': 'es_ES', 'zh_CN': 'en_US', 'zh_TW': 'en_US'}
SORTS = ['KarmaChakra', 'KarmaChakraCharge', 'KarmaHeavenlyWave', 'KarmaHeavenlyWaveC', 'KarmaMantraSBHaste', 'KarmaMantraSBSlow', 'KarmaSoulShield',
         'KarmaSoulShieldC', 'KarmaSpiritBond', 'KarmaSpiritBondC', 'KarmaSpiritBondEnemyTooltip']
ATTAQUES = ['KarmaBasicAttack', 'KarmaBasicAttack2', 'KarmaCritAttack']  # noms encore pris par la Karma du 3.12


def octets(p):
    with open(p, 'rb') as f: return f.read()


def voix(table, index, langue):
    """(.fev d'origine, petite banque, règle de renvoi) d'une langue."""
    def dernier(ext): return max(x for x in index[langue.lower(), ext] if x[0] <= VERSIONS[langue])
    source = archive.fichier(table, dernier('fev')[1]); f = Fev(source)
    ondes = sorted({(w[2], w[0].split('/')[-1], w[3]) for _, i in f.groupes['/Dialogue/Karma']['sons'] for w in f.definitions[i]['ondes']})
    _, fid, taille = dernier('fsb')
    ids = archive.liste(archive.morceaux(table, [fid])[fid]); pos = [0]
    for i in ids: pos.append(pos[-1] + table(i)[2])
    if pos[-1] != taille: raise ValueError(langue + ' : banque incomplète')

    def lire(a, b):
        n = [j for j in range(len(ids)) if pos[j] < b and pos[j + 1] > a]; d = archive.morceaux(table, [ids[j] for j in n])
        return b''.join(d[ids[j]] for j in n)[a - pos[n[0]]:][:b - a]
    banque = fsb.lire(lire(0, 48 + struct.unpack_from('<I', lire(0, 48), 8)[0]))
    sons = [banque['sons'][i] for i, _, _ in ondes]; a = sons[0]['debut']; d = lire(a, sons[-1]['debut'] + sons[-1]['taille'])
    for s, (_, nom, ms) in zip(sons, ondes):
        if not nom.lower().startswith(s['nom'].lower()) or abs(fsb.duree(s) - ms) > 30: raise ValueError('%s : %s lu, %s attendu' % (langue, s['nom'], nom))
    empreinte = b'KarmaS2' + bytes([len(langue)])
    petite = fsb.assembler(banque['entete'], empreinte, [(s['fiche'], d[s['debut'] - a:s['debut'] - a + s['taille']]) for s in sons])
    return source, petite, dict(nom='LoL_VO_oldkarma_' + langue, empreinte=empreinte.hex(), ordre=[i for i, _, _ in ondes])


def monter_voix(fev):
    """Les répliques de ses sorts au volume de ses autres répliques : plus basses dans ses fichiers d'origine, montées à la demande du projet."""
    f = Fev(fev); sortie = bytearray(fev); autres = f.groupes['/Dialogue/OldKarma']
    p = autres['evenements'][0]['guid'] + 16; volume = fev[p:p + 4]  # le volume (flottant) suit l'identifiant de l'événement
    for nom, groupe in f.groupes.items():
        if not nom.startswith('/Dialogue/OldKarma/'): continue
        for e in groupe['evenements']: sortie[e['guid'] + 16:e['guid'] + 20] = volume
    return bytes(sortie)


def main():
    jeu, index_, sfx, dossier, sortie = sys.argv[1:6]
    sortie = os.path.join(sortie, 'DATA', 'Sounds', 'FMOD'); os.makedirs(sortie, exist_ok=True)
    ancien = os.path.join(jeu, 'DATA', 'Sounds', 'FMOD')
    noms = {x: 'Old' + x for x in ATTAQUES} | {x: x for x in SORTS}
    neuf, banques, _ = fusion(octets(os.path.join(ancien, 'LoL_Audio.fev')), octets(sfx), '/Spells', noms)
    with open(os.path.join(sortie, 'LoL_Audio.fev'), 'wb') as f: f.write(neuf)
    for b in banques: shutil.copy(os.path.join(ancien, b + '.fsb'), sortie)
    index = {}
    for l in open(index_, encoding='utf-8'):
        m = re.match(r'live/projects/lol_game_client_(\w+)/releases/0\.0\.0\.(\d+)/files/\S*/((?:LoL_Audio|VOBank)_\w+\.f\w\w)\t(\w+)\t(\d+)', l, re.I)
        if m: index.setdefault((m[1].lower(), m[3][-3:].lower()), []).append((int(m[2]), int(m[4], 16), int(m[5])))
    table = archive.Table(); lues = {}
    for langue in [*VERSIONS, *REPLI]:
        origine = REPLI.get(langue, langue)
        if origine not in lues:
            lues[origine] = voix(table, index, origine)
            with open(os.path.join(sortie, 'LoL_VO_oldkarma_%s.fsb' % origine), 'wb') as f: f.write(lues[origine][1])
        source, _, renvoi = lues[origine]
        fev, _, _ = fusion(source, octets(os.path.join(dossier, 'LoL_Audio_%s.fev' % langue)), '/Dialogue', {'Karma': 'OldKarma'}, renvoi)
        fev = monter_voix(fev)
        with open(os.path.join(sortie, 'LoL_Audio_%s.fev' % langue), 'wb') as f: f.write(fev)
        print(langue, 'prête', flush=True)


if __name__ == '__main__': main()
