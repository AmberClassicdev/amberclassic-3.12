# Données du jeu

Outils qui extraient le client 3.12 de l'archive publique et relèvent ce qui change depuis le 1.0.0.150.
Les relevés contiennent des valeurs du client : ils restent hors du dépôt.

Dépendances : `pip install numpy requests zstandard lupa`.

| Outil | Rôle |
|---|---|
| `outils/archive.py` | télécharge une version du jeu et contrôle chaque fichier par MD5 |
| `outils/rlsm.py` | lit un `releasemanifest` |
| `outils/inibin.py` | lit une fiche `.inibin` |
| `outils/noms.py` | retrouve le nom des clés des fiches |
| `outils/comparer.py` | compare champions, sorts, objets, runes, maîtrises et cartes |
| `outils/scripts.py` | charge les `.luaobj` et dit lesquels portent du code |
| `outils/comparer_scripts.py` | compare les scripts et les fichiers des cartes |
| `outils/recouper.py` | recoupe les notes de patch avec les fiches du 3.12 |
| `outils/conv.py`, `outils/empaqueter.py` | conversion des `.luaobj`, mise en archive |
| `outils/voix.py` | construit les paquets de voix des treize autres langues, avec leur empreinte |
| `outils/chinois.py`, `outils/chinois.json` | construit les deux paquets chinois (textes et voix), pris au serveur de tournoi en 3.12.0.251 |
| `outils/boutique.py` | écrit la liste de prix et les soldes de la boutique depuis l'historique du wiki |
| `outils/journal.py` | écrit la page du Journal de Justice et ses images depuis le wiki |

L'usage de chaque outil est en tête de son fichier.

## À savoir

- Une clé `Section*Map10_Nom` remplace `Section*Nom` sur la carte 10. Même chose avec `Map8_`.
- Les scripts de sorts, d'objets et de personnages du 3.12 n'ont pas de code, seulement des réglages et des préchargements.
- La fiche donne la valeur de base d'un champion ; les notes de patch donnent souvent la valeur au niveau 1 (base + un palier).
- La régénération est par seconde dans la fiche et pour 5 secondes dans les notes.
