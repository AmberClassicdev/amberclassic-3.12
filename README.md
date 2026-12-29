# amberclassic-3.12

Serveur pour le client League of Legends 3.12 (jeu 3.12.0.258, AIR 3.12). Projet non officiel, sans lien avec l'éditeur du jeu, en cours.

Ce dépôt contient le code de la version 0.1.9 (29/12/2026).

## État

- Connexion, salon, sélection des champions et parties, avec le client 3.12.
- 116 champions et quatre cartes : Faille de l'invocateur, Twisted Treeline, Crystal Scar, Howling Abyss.
- Bots sur les quatre cartes, pages de runes et de maîtrises par rôle : ajouts du projet, absents du jeu d'origine.
- Tout n'a pas été vu dans le vrai client.

## Contenu du dépôt

- `150/` et `host/` : le serveur et l'appli joueur, partis du code de la ligne 150.
- `150/scripts/` : scripts des sorts, objets et champions écrits pour ce projet.
- `protocole/` : table des paquets et outils du protocole de jeu.
- `donnees/` : outils d'extraction et de comparaison des données du jeu.
- `air/` : écarts entre les clients AIR 1.70 et 3.12, et outils pour les relever.

## Serveur Linux

Le paquet se construit avec `150/tools/build-linux-host.sh`. L'installation, la mise à jour, le retour en arrière et les ports sont
décrits dans `150/tools/linux-host/README.txt`.

Il faut sa propre copie du jeu et du client AIR. Aucun fichier du client, replay ou extrait n'est versionné ici.

Le code est sous licence MIT (`LICENSE`). Les licences tierces sont dans `NOTICE`.
