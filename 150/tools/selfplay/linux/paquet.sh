#!/usr/bin/env bash
# Builds duels-robots-312.run. The game's data come from the owner's own files, never from the repository.
#   paquet.sh <tool: self-contained linux-x64 publish> <exehost> <game: the folder that holds game/ and projects/> <python: bin/, lib/> <window: fenetre/ published as one file> <version> <out.run>
set -euo pipefail
tool=$1; exehost=$2; game=$3; python=$4; window=$5; version=$6; out=$7
here=$(cd "$(dirname "$0")" && pwd)
p=$(mktemp -d); trap 'rm -rf "$p"' EXIT
mkdir -p "$p"/{exehost,fenetre,reglages,modeles,resultats,parties}
cp -r "$tool" "$p/outil"; cp "$exehost" "$p/exehost/exehost"; cp -r "$game" "$p/jeu"; cp -a "$python" "$p/python"
cp -r "$here/../../../scripts" "$p/scripts"
cp "$window/DuelsRobots" "$p/fenetre/"
cp "$here"/{duels.py,duels.sh,fenetre.sh,file.txt,MODE-EMPLOI.txt} "$p/"
cp "$here/versions.json" "$p/modeles/"
echo "$version" > "$p/VERSION"
find "$p" -name __pycache__ -prune -exec rm -rf {} +
chmod -R u+rwX,go+rX,go-w "$p"; chmod +x "$p"/{duels.sh,fenetre.sh,fenetre/DuelsRobots,exehost/exehost,outil/Amberline.Tools,python/bin/python3.12}
tar -C "$p" --owner=0 --group=0 --sort=name -cf - . | xz -T0 -6 > "$out.tar.xz"
lines=$(($(wc -l < "$here/installer.sh") + 1))
sed "s/__VERSION__/$version/; s/__LINE__/$lines/g; s/__SHA__/$(sha256sum "$out.tar.xz" | cut -d' ' -f1)/" "$here/installer.sh" > "$out"
cat "$out.tar.xz" >> "$out"; rm "$out.tar.xz"
ls -la "$out"
