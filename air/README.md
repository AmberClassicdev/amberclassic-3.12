# AIR 3.12

- `AIR-312.md` : écarts entre AIR 1.70 et AIR 3.12, ce qui a été adapté, ce qui ne l'est pas.
- Outils de lecture du client (Python 3, aucun module à installer). Ils lisent un dossier client et n'y écrivent rien.

| Outil | Usage |
|---|---|
| `disall.py <client> <dis.txt>` | désassemble toutes les classes |
| `decomp.py <client> <src.txt>` | même contenu, sous forme d'expressions lisibles |
| `dto.py <client> <dis.txt> <classes.json>` | classes échangées avec le serveur, champs et types |
| `ops2.py`, `calls.py <dis.txt>` | appels distants (service, opération, nombre d'arguments) |
| `cmp.py <classes A> <classes B> <dis A> <dis B>` | écarts de classes, de champs et d'appels |
| `mdiff.py <src A> <src B> <motif>` | écarts méthode par méthode (`STAT` en plus : liste seule) |

Les sorties viennent du client : elles restent hors de Git.

## Contrôles

Les contrôles `server.air170-*` et `server.air312-*` ont besoin de `150/tools/air/air312-classes.json` (ignoré par Git) :

    python3 -I air/disall.py <client 3.12> /tmp/dis312.txt
    python3 -I air/dto.py <client 3.12> /tmp/dis312.txt 150/tools/air/air312-classes.json

Sous Linux : compiler `150/tests/Amberline.Tests` avec `-p:EnableWindowsTargeting=true -p:AmberlineRuntime=linux-x64`, retirer
`Microsoft.WindowsDesktop.App` de `Amberline.Tests.runtimeconfig.json`, puis lancer `Amberline.Tests.dll <noms>` depuis `150/` avec
`AIR_CLIENT_ROOT` (client AIR 3.12) et `GAME_DATA_ROOT` (données du jeu).
