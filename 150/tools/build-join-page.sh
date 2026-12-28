#!/bin/sh
# NOT RETAIL (Amber addition): renders the 3.12 line's invite page (InviteLink.Page) for a release of the players' app:
#   sh 150/tools/build-join-page.sh <version, e.g. 0.1.0> <folder with that release's player .exe and .AppImage> <new output folder>
# The page goes to join/ beside the two files on the file host. Nothing is published.
set -eu

[ $# -eq 3 ] || { echo "Usage: sh $0 <version> <folder of the player files> <new output folder>" >&2; exit 2; }
VERSION=$1
FILES=$2
OUT=$3
PAGE=$(cd "$(dirname "$0")/join" && pwd)
EXE="$FILES/Amberline-312-Player-$VERSION.exe"
APP="$FILES/Amberline-312-Player-$VERSION-x86_64.AppImage"
[ -f "$EXE" ] && [ -f "$APP" ] || { echo "$FILES must hold $(basename "$EXE") and $(basename "$APP")." >&2; exit 2; }
[ ! -e "$OUT" ] || { echo "The output folder $OUT exists. Choose a new one." >&2; exit 2; }
sha() { sha256sum "$1" | cut -d' ' -f1; }
megabytes() { echo $((($(stat -c %s "$1") + 500000) / 1000000)); }
mkdir -p "$OUT"
cp "$PAGE/style.css" "$PAGE/join.js" "$OUT/"
sed -e "s|@VERSION@|$VERSION|g" -e "s|@EXESIZE@|$(megabytes "$EXE")|" -e "s|@APPSIZE@|$(megabytes "$APP")|" -e "s|@EXESHA@|$(sha "$EXE")|" \
  -e "s|@APPSHA@|$(sha "$APP")|" "$PAGE/index.html" > "$OUT/index.html"
if grep -q '@[A-Z]*@' "$OUT/index.html"; then echo "The page has an unrendered token." >&2; exit 1; fi
echo "Built $OUT"
