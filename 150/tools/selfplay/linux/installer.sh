#!/usr/bin/env bash
# Head of duels-robots-312.run: unpacks what follows the last line into ~/duels-robots-312 (or the folder given) and adds a menu entry.
# Run again over an older one, it keeps the results and the kept games. While the tool that plays is the same, duels that run are left running.
set -euo pipefail
dossier=${1:-$HOME/duels-robots-312}
echo "Duels des robots du 3.12, version __VERSION__"
fail() { echo; echo "Installation arrêtée : $1"; echo "Rien n'a été changé."; exit 1; }
[ "$(uname -m)" = x86_64 ] || fail "ce programme demande un processeur x86-64."
[ "$(id -u)" != 0 ] || [ "${DUELS_ROBOTS_ROOT:-}" = 1 ] || fail "lance-le sans sudo, avec ton compte normal."
if [ -e "$dossier" ] && [ ! -f "$dossier/duels.py" ]; then fail "le dossier $dossier existe déjà et contient autre chose. Renomme-le puis recommence."; fi
mkdir -p "$(dirname "$dossier")"
libre=$(df -Pk "$(dirname "$dossier")" | awk 'NR==2 {print int($4/1048576)}')
[ "$libre" -ge 13 ] || fail "il reste $libre Go sur le disque, il en faut 13."
echo "Contrôle du fichier..."
[ "$(tail -n +__LINE__ "$0" | sha256sum | cut -d' ' -f1)" = __SHA__ ] || fail "le fichier est incomplet. Télécharge-le de nouveau."
neuf="$dossier.nouveau"
rm -rf "$neuf"; mkdir -p "$neuf"
trap 'rm -rf "$neuf"' EXIT
echo "Décompression dans $dossier..."
tail -n +__LINE__ "$0" | tar -xJf - -C "$neuf"
bash "$neuf/duels.sh" check || fail "un élément ne marche pas sur ce PC. Copie le texte ci-dessus dans la discussion du projet."
if [ -d "$dossier" ] && diff -rq "$neuf/outil" "$dossier/outil" && diff -rq "$neuf/scripts" "$dossier/scripts" && diff -q "$neuf/exehost/exehost" "$dossier/exehost/exehost" && diff -q "$neuf/file.txt" "$dossier/file.txt"; then
    # The same games: only what shows them is replaced, each file at once, under duels that may be running.
    for piece in duels.py duels.sh fenetre.sh MODE-EMPLOI.txt VERSION; do mv -f "$neuf/$piece" "$dossier/$piece"; done
    rm -rf "$dossier/fenetre"; mv "$neuf/fenetre" "$dossier/fenetre"
    echo "Les parties déjà jouées sont gardées. Des duels en cours continuent."
else
    if [ -f "$dossier/verrou" ] && ! flock -n "$dossier/verrou" true; then fail "des duels tournent. Arrête-les, puis recommence."; fi
    # The tool names a game after its own build: a series begun with another one would be played again and counted twice.
    for journal in "$dossier"/resultats/*.jsonl; do
        if [ -s "$journal" ] && [ ! -f "${journal%.jsonl}.fini" ]; then fail "la série $(basename "$journal" .jsonl) est commencée. Laisse-la finir, puis recommence."; fi
    done
    if [ -d "$dossier" ]; then
        for garde in resultats parties envois reglages.json; do
            if [ -e "$dossier/$garde" ]; then rm -rf "${neuf:?}/$garde"; mv "$dossier/$garde" "$neuf/$garde"; fi
        done
        rm -rf "$dossier"
    fi
    mv "$neuf" "$dossier"
fi
menu="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$menu"
printf '[Desktop Entry]\nType=Application\nName=Duels de robots 3.12\nComment=Robots contre robots sur le serveur 3.12\nExec=bash "%s/fenetre.sh"\nIcon=applications-games\nTerminal=false\nCategories=Game;\n' "$dossier" > "$menu/duels-robots-312.desktop"
update-desktop-database "$menu" 2>/dev/null || true
echo; echo "Installé. « Duels de robots 3.12 » est dans le menu des applications."
if [ -t 0 ] && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    read -r -p "Entrée pour ouvrir la fenêtre. Tu pourras fermer ce terminal."
    setsid bash "$dossier/fenetre.sh" < /dev/null > /dev/null 2>&1 &
    sleep 4
    if ! kill -0 $! 2>/dev/null; then echo "La fenêtre ne s'est pas ouverte :"; tail -n 5 "$dossier/fenetre.txt"; echo "En attendant, le même programme marche dans ce terminal : bash \"$dossier/duels.sh\""; fi
elif [ -t 0 ]; then echo "Sans écran : bash \"$dossier/duels.sh\""; fi
exit 0
