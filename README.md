# amberclassic-3.12

Serveur pour le client League of Legends 3.12 (jeu 3.12.0.258, AIR 3.12). Projet non officiel, sans lien avec l'éditeur du jeu, en cours.

Ce dépôt contient le code de la version 0.1.19 (02/01/2027).

## État

- Connexion, salon, sélection des champions et parties, avec le client 3.12.
- 116 champions et quatre cartes : Faille de l'invocateur, Twisted Treeline, Crystal Scar, Howling Abyss.
- Bots sur les quatre cartes, pages de runes par style et de maîtrises par rôle : ajouts du projet, absents du jeu d'origine.
- Tout n'a pas été vu dans le vrai client.

## Contenu du dépôt

- `150/` et `host/` : le serveur et l'appli joueur, partis du code de la ligne 150.
- `150/scripts/` : scripts des sorts, objets et champions écrits pour ce projet.
- `protocole/` : table des paquets et outils du protocole de jeu.
- `donnees/` : outils d'extraction et de comparaison des données du jeu.
- `air/` : écarts entre les clients AIR 1.70 et 3.12, et outils pour les relever.

## Téléchargements

Les versions portent l'étiquette `p312-v<version>` sur la page [Releases](https://github.com/AmberClassicdev/amberclassic-3.12/releases).

| Fichier | Pour |
|---|---|
| `Amberline-312-<version>-win-x64.zip` | héberger sous Windows : le serveur et son installation |
| `Amberline-312-<version>-linux-x64.tar.gz` | héberger sous Linux (systemd) |
| `Amberline-312-Player-<version>.exe` | jouer sous Windows |
| `Amberline-312-Player-<version>-x86_64.AppImage` | jouer sous Linux (essai) |

Chaque fichier a son `.sha256`. Aucun ne contient de fichier du jeu : il faut sa propre copie du jeu 3.12 et du client AIR 3.12.

## Héberger un serveur

Sous Windows 10 ou 11 (64 bits) :

1. Télécharger `Amberline-312-<version>-win-x64.zip` et le décompresser.
2. Double-cliquer sur `START-HERE.cmd`, indiquer le jeu et le client AIR (dossiers ou zip du client), puis le dossier d'installation.
3. Suivre la page qui s'ouvre dans le navigateur : nom du serveur, dossiers, compte, adresse.
4. Choisir **Add a user**, puis envoyer le lien d'invitation et le message affiché.

Sous Linux : décompresser l'archive, puis suivre son `README.txt`.

Guide complet, en anglais : [150/HOSTING.md](150/HOSTING.md). Codes d'erreur : [150/TROUBLESHOOTING.md](150/TROUBLESHOOTING.md).

| Usage | Port | Ouvert sur Internet |
|---|---|---|
| Page de gestion | TCP 8690 | non |
| Connexion des joueurs (HTTPS) | TCP 8691 | oui |
| Client AIR (RTMP) | TCP 2399 | non |
| Chat | TCP 5242 | non |
| Parties, un port par partie | UDP 5519 à 5522 | oui |

## Rejoindre un serveur

1. Ouvrir le lien d'invitation, télécharger Amberline 312 Player et l'ouvrir.
2. Choisir **Join** sur la page, puis **Yes** dans l'appli.
3. L'appli installe le jeu, depuis le serveur ou depuis sa propre copie.

Sous Linux : [150/LINUX.md](150/LINUX.md).

<a id="build-from-source"></a>
## Construire depuis le code

Il faut le SDK .NET indiqué dans `global.json`, PowerShell 7.5 ou plus récent, et Zig. Le paquet Windows :

```powershell
pwsh -NoProfile -File ./host/tools/build-server.ps1 -Patch 150 -Layout Home -Version <x.y.z> -GameRoot <dossier du jeu> -AirRoot <dossier du client AIR>
```

Le paquet Linux :

```sh
sh 150/tools/build-linux-host.sh <version> <dossier du jeu> <dossier du client AIR> <nouveau dossier de sortie>
```

Il faut sa propre copie du jeu et du client AIR. Aucun fichier du client, replay ou extrait n'est versionné ici.

Le code est sous licence MIT (`LICENSE`). Les licences tierces sont dans `NOTICE`.
