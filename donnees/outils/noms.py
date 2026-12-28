"""Construit la liste des noms de clés (« Section*Nom ») des fiches .inibin, contrôlés par leur empreinte.

    python3 -I noms.py <sortie.txt> <liste de candidats>...

Un candidat est retenu seulement si une fiche des dossiers de données contient son empreinte (DOSSIERS, séparés par « : »).
Un fichier .cpp est lu comme la table de RiotZed ({0x..., "Section", "Nom", ...}) ; un autre fichier, comme une liste, un nom par ligne.
noms-cles.txt, déjà produit, peut lui-même servir de liste de candidats.
Sources : la table du dépôt public RiotZed (MIT), les chaînes de l'exécutable 3.12, les .ini en clair, et les listes numérotées ci-dessous.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inibin


def numerotes():
    for s in ('ItemInclusionList', 'UnpurchasableItemList', 'ItemInclusionListTutorial', 'UnpurchasableItemListTutorial'):
        for i in range(200): yield f'{s}*Item{i}'
    for n in ('TextFlags', 'GameModes', 'Ranks'): yield 'SpellData*' + n
    for n in ('SearchTags', 'MagicRank', 'ChasingAttackRangePercent', 'DefenseRank', 'DifficultyRank', 'AttackRank', 'PostAttackMoveDelay'): yield 'Data*' + n
    for e in range(1, 11):
        for l in range(0, 7): yield f'SpellData*Effect{e}Level{l}Amount'
    for l in range(1, 7):
        for n in ('CastRadius', 'CastRange', 'Cooldown', 'ManaCost', 'MaxAmmo', 'AmmoRechargeTime', 'AmmoUsed', 'AmmoCount', 'CastRangeGrowthMax', 'ChannelDuration', 'DelayCast'): yield f'SpellData*{n}{l}'
    for i in range(1, 19): yield f'EXP*Level{i}'


def main():
    cles = set()
    for r in os.environ['DOSSIERS'].split(':'):
        for b, _, fs in os.walk(r):
            for f in fs:
                if f.lower().endswith('.inibin'): cles |= set(inibin.load(os.path.join(b, f)))
    noms = {}
    cands = list(numerotes())
    for p in sys.argv[2:]:
        t = open(p, encoding='utf-8').read()
        cands += [f'{a}*{b}' for a, b in re.findall(r'\{0x[0-9a-f]+u, "([^"]*)", "([^"]*)"', t)] if p.endswith('.cpp') else t.split('\n')
    for n in cands:
        k = inibin.h(n)
        if k in cles: noms.setdefault(k, n)
    # Valeurs propres à une carte : « Section*Map10_Nom » remplace « Section*Nom » sur la carte 10.
    for n in list(noms.values()) + cands:
        if '*' not in n: continue
        a, b = n.split('*', 1)
        for m in (1, 3, 4, 8, 10, 11, 12):
            x = f'{a}*Map{m}_{b}'; k = inibin.h(x)
            if k in cles: noms.setdefault(k, x)
    open(sys.argv[1], 'w', encoding='utf-8').write('\n'.join(sorted(noms.values())) + '\n')
    print('clés', len(cles), 'nommées', len(noms))


if __name__ == '__main__': main()
