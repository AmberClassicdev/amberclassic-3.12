#!/bin/sh
# NOT RETAIL (Amber addition): builds the Linux host package of the 3.12 line:
#   sh 150/tools/build-linux-host.sh <version, e.g. 0.1.0> <3.12 game folder> <AIR 3.12 client folder> <new output folder> [store content folder] [home content folder]
# It publishes the match server, the Platform and the players' companion (Windows x64), builds the ENet library, and lays them out as an install
# (app/server, app/platform, app/bootstrap) with linux-host/amberline.sh (install, update, rollback) and its unit. The game and AIR folders are only
# read: the build stops when a file of the package has the SHA-256 of one of theirs. The store content folder (prices.json, sales.json) goes to
# content/store and the home content folder (story.html and its pictures, donnees/outils/journal.py) to content/home; install and update copy into the
# data folder what it does not have yet. exehost is left out: it is not ported to 3.12, and the server then uses its own
# movement code. It writes Amberline-312-<version>-linux-x64.tar.gz and its .sha256. Needs the .NET SDK, python3, and Zig, or gcc for a package
# that only runs on this machine's glibc or a newer one. Nothing is published.
set -eu

[ $# -ge 4 ] && [ $# -le 6 ] || { echo "Usage: sh $0 <version> <game folder> <AIR client folder> <new output folder> [store content folder] [home content folder]" >&2; exit 2; }
VERSION=$1
GAME=$(cd "$2" && pwd)
AIR=$(cd "$3" && pwd)
OUT=$4
STORE=${5:+$(cd "$5" && pwd)}
HOME_PAGES=${6:+$(cd "$6" && pwd)}
printf '%s' "$VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || { echo "The version must look like 0.1.0." >&2; exit 2; }
[ ! -e "$OUT" ] || { echo "The output folder $OUT exists. Choose a new one." >&2; exit 2; }
LINE_DIR=$(cd "$(dirname "$0")/.." && pwd)
ROOT=$(cd "$LINE_DIR/.." && pwd)
[ -z "$(git -C "$ROOT" status --porcelain)" ] || { echo "The checkout has local changes: commit them first, so the package names one source commit." >&2; exit 1; }
COMMIT=$(git -C "$ROOT" rev-parse HEAD)

mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
WORK=$(mktemp -d "$OUT/work.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
NAME="Amberline-312-$VERSION-linux-x64"
STAGE="$WORK/$NAME"
IDENTITY="patch312-linux-x64-$(date -u +%Y%m%d-%H%M%S)"
mkdir -p "$STAGE/app/bootstrap"

publish() { # project, runtime, output, more options
  project=$1; runtime=$2; output=$3; shift 3
  dotnet publish "$LINE_DIR/src/$project/$project.csproj" -c Release -r "$runtime" --self-contained true --artifacts-path "$WORK/build-$project" \
    -o "$output" "-p:InformationalVersion=$IDENTITY" -p:DebugType=none "$@"
}
publish Amberline.Server linux-x64 "$STAGE/app/server" -p:AmberlineRuntime=linux-x64
publish Amberline.Platform linux-x64 "$STAGE/app/platform" -p:AmberlineRuntime=linux-x64
publish Amberline.AirCompanion win-x64 "$WORK/companion" -p:AmberlineArchiveInstaller=false -p:EnableWindowsTargeting=true
[ ! -e "$WORK/companion/SharpCompress.dll" ] || { echo "The companion was published with the client-files installer." >&2; exit 1; }

ENET="$LINE_DIR/native/enet"
if [ -n "${ZIG:-}" ] || command -v zig >/dev/null 2>&1; then
  sh "$ENET/build.sh" "$STAGE/app/server"
else
  echo "Zig was not found: the ENet library is built with gcc, for this machine's glibc or a newer one."
  gcc -shared -fPIC -O2 -I"$ENET/include" -DAMBERLINE_ENET_BRIDGE_BUILD -DENET_BUILDING_LIB -DHAS_POLL -DHAS_FCNTL -DHAS_INET_PTON -DHAS_INET_NTOP \
    -DHAS_MSGHDR_FLAGS -DHAS_SOCKLEN_T -DHAS_GETADDRINFO -DHAS_GETNAMEINFO -DHAS_GETHOSTBYNAME_R -DHAS_GETHOSTBYADDR_R \
    -Wl,-soname,libamberline_enet.so -s -o "$STAGE/app/server/libamberline_enet.so" "$ENET/callbacks.c" "$ENET/compress.c" "$ENET/host.c" \
    "$ENET/list.c" "$ENET/packet.c" "$ENET/peer.c" "$ENET/protocol.c" "$ENET/unix.c" "$ENET/amberline_enet_bridge.c"
fi

find "$STAGE" "$WORK/companion" -name '*.pdb' -delete
chmod +x "$STAGE/app/server/Amberline.Server" "$STAGE/app/platform/Amberline.Platform"
cp "$LINE_DIR/tools/linux-host/amberline.sh" "$LINE_DIR/tools/linux-host/amberline-312.service" "$LINE_DIR/tools/linux-host/README.txt" "$STAGE/"
chmod +x "$STAGE/amberline.sh"
if [ -n "$STORE" ]; then
  mkdir -p "$STAGE/content/store"
  cp "$STORE/prices.json" "$STORE/sales.json" "$STAGE/content/store/"
fi
if [ -n "$HOME_PAGES" ]; then
  [ -f "$HOME_PAGES/story.html" ] || { echo "The home content folder has no story.html." >&2; exit 2; }
  mkdir -p "$STAGE/content/home"
  cp "$HOME_PAGES"/* "$STAGE/content/home/"
fi

# No file of the game or AIR client goes in; then companion.zip, the app folder's BUILD.json (HostVersion reads the version from it) and the list
# amberline.sh checks.
python3 -I - "$STAGE" "$WORK/companion" "$GAME" "$AIR" "$VERSION" "$IDENTITY" "$COMMIT" <<'PY'
import datetime, hashlib, json, os, sys, zipfile
stage, companion, game, air, version, identity, commit = sys.argv[1:]
app = os.path.join(stage, "app")
def walk(top):
    for folder, _, names in os.walk(top):
        for name in names: yield os.path.join(folder, name)
def digest(path):
    with open(path, "rb") as data: return hashlib.file_digest(data, "sha256").hexdigest()
package = {}
for top in (stage, companion):
    for path in walk(top):
        if os.path.splitext(path)[1].lower() in (".luaobj", ".inibin", ".troybin", ".swf", ".dds", ".skn", ".skl", ".anm", ".fsb", ".fev", ".lrf", ".pfx"):
            sys.exit(f"The package holds a client file or a certificate: {path}")
        if os.path.getsize(path): package.setdefault(os.path.getsize(path), {})[digest(path)] = path
for top in (game, air):
    for path in walk(top):
        same = package.get(os.path.getsize(path))
        if same and (found := same.get(digest(path))): sys.exit(f"{found} is a file of the client: {path}")
with zipfile.ZipFile(os.path.join(app, "bootstrap", "companion.zip"), "w", zipfile.ZIP_DEFLATED) as out:
    for path in sorted(walk(companion)): out.write(path, os.path.relpath(path, companion))
files = [{"path": os.path.relpath(path, app), "bytes": os.path.getsize(path), "sha256": digest(path).upper()} for path in sorted(walk(app))]
build = {"component": "amberline-host", "runtime": "linux-x64", "buildIdentity": identity, "version": version,
         "builtAtUtc": datetime.datetime.now(datetime.timezone.utc).isoformat(), "sourceCommit": commit, "sourceHasLocalChanges": False, "files": files}
with open(os.path.join(app, "BUILD.json"), "w", encoding="utf-8") as out: json.dump(build, out, indent=2)
with open(os.path.join(app, "SHA256SUMS"), "w", encoding="utf-8") as out:
    out.writelines(f"{file['sha256'].lower()}  {file['path']}\n" for file in files)
PY

tar -C "$WORK" --owner=0 --group=0 --numeric-owner -czf "$OUT/$NAME.tar.gz" "$NAME"
(cd "$OUT" && sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256")
echo "Built $OUT/$NAME.tar.gz"
