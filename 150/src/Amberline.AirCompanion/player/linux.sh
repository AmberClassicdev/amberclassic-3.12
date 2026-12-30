#!/bin/sh
# @NAME@ for Linux (line @LINE@, release @TAG@, version @VERSION@). Run it with sh, as your own user (never as root):
#   sh FILE                  install or repair (no administrator password; the first run downloads about 1 GB)
#   sh FILE --invite LINK    the browser's Join: the player takes the invite link
#   sh FILE --shortcut ID    start a server, as its Windows shortcut does
#   sh FILE --collect-logs   one zip of logs in Downloads, with the server's address replaced by "the server"
#   sh FILE --uninstall      remove the player, its game files and its links (asks first)
# Linux support is a test.
# NOT RETAIL (Amber addition): the 3.12 line's own copy of the players' Linux script (the 132 line's is
# host/src/Amberline.AirCompanion/player/linux.sh, release branches of 20/12/2026), so the 3.12 line stands alone. Rendered by
# 150/tools/build-linux-appimage.sh into the AppImage. Differs from the 132 copy in the free space it asks for, and KIT_DRY_RUN no longer
# fails at the DirectX check (it never installs the file).
set -eu

LINE="@LINE@"
NAME="@NAME@"
SCHEME="@SCHEME@"
INSTALL="@INSTALL@"
APP_FILE="@APPFILE@"
APP_URL="@APPURL@"
APP_SHA256="@APPSHA256@"

# Pins: the compatibility layer that runs the Windows programs (one place for every version and hash).
UMU_VERSION=1.4.4
UMU_SHA256=eb590691841f7fad3fc3ad8fd5db4ccb87849fe7948e62b28ece7a4ee48cc851
UMU_URL="https://github.com/Open-Wine-Components/umu-launcher/releases/download/$UMU_VERSION/umu-launcher-$UMU_VERSION-zipapp.tar"
PROTON=GE-Proton11-12
PROTON_SHA256=0595159e417c3dbbfb7cc3ae0d3ed15a617cc607aa23ef756ea79029d7af5d70
PROTON_URL="https://github.com/GloriousEggroll/proton-ge-custom/releases/download/$PROTON/$PROTON-x86_64.tar.gz"
PROTON_SIZE=566859228
# NOT RETAIL (owner, 30/12/2026): the AIR client and the game draw through DXVK on Linux (AIR on WineD3D's OpenGL flickered and went black
# when its window moved, KDE Plasma on Wayland with NVIDIA). Only the 32-bit d3d9.dll of the official DXVK 3.2.1 archive is kept; the player
# tool puts it beside LolClient.exe and League of Legends.exe (LinuxDxvk.cs). DXVK is zlib-licensed.
DXVK_VERSION=3.2.1
DXVK_SHA256=18798917339c189a6b310f7f72a52fb85bbffc3b2c947b7934b5d271e522405c
DXVK_URL="https://github.com/doitsujin/dxvk/releases/download/v$DXVK_VERSION/dxvk-$DXVK_VERSION.tar.gz"
DXVK_D3D9_SHA256=a55b3977be2d0772acdecab9c8dd77737ca796482cc9153ebd98e4a915bcfa99

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
KIT="$DATA/amberline-$LINE"
PREFIX="$KIT/prefix"
PROGRAMS="$PREFIX/drive_c/users/steamuser/AppData/Local/Programs/$INSTALL"
SERVERS="$PROGRAMS/servers"
APPS="$DATA/applications"
SCHEME_FILE="$SCHEME.desktop"
KIT_EXEC="$KIT/kit.sh"
case "$KIT_EXEC" in
  *" "*) KIT_EXEC="\"$KIT_EXEC\"" ;;
esac

# The scripts that read the server list and the logs (python3 -I, no new dependency).
PY_SERVERS='
import json, os, re, sys
root = sys.argv[1]
names = sorted(os.listdir(root)) if os.path.isdir(root) else []
for name in names:
    if not re.fullmatch(r"[0-9a-f]{16}", name):
        continue
    try:
        with open(os.path.join(root, name, "server.json"), encoding="utf-8") as handle:
            server = json.load(handle)
    except (OSError, ValueError):
        continue
    server_name = server.get("name") if isinstance(server, dict) else None
    if isinstance(server_name, str) and re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9 ._-]{0,38}[A-Za-z0-9])?", server_name):
        print(name, server_name)
'
PY_LOGS='
import glob, json, os, sys, zipfile
kit, out = sys.argv[1], sys.argv[2]
prefix = os.path.join(kit, "prefix", "drive_c")
hosts = set()
for path in glob.glob(os.path.join(prefix, "users", "steamuser", "AppData", "Local", "Programs", "*", "servers", "*", "server.json")):
    try:
        with open(path, encoding="utf-8") as handle:
            host = json.load(handle).get("host")
    except (OSError, ValueError, AttributeError):
        continue
    if isinstance(host, str) and host:
        hosts.add(host.encode("utf-8"))
patterns = [
    os.path.join(kit, "kit.log"),
    os.path.join(kit, "umu.log"),
    os.path.join(prefix, "users", "steamuser", "AppData", "Local", "@PLAYERDIR@", "logs", "*.log"),
    os.path.join(prefix, "users", "steamuser", "AppData", "Local", "Programs", "@INSTALL@", "*", "logs", "*.log"),
    os.path.join(prefix, "Logs", "Game - R3d Logs", "*"),
]
files = sorted({path for pattern in patterns for path in glob.glob(pattern) if os.path.isfile(path)})
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as archive:
    for path in files:
        with open(path, "rb") as handle:
            data = handle.read()
        for host in sorted(hosts, key=len, reverse=True):
            data = data.replace(host, b"the server")
        archive.writestr(os.path.relpath(path, kit), data)
print(len(files))
'
PY_DXVK='
# DXVK 3.x needs a graphics card with a recent driver (Vulkan 1.3 and the extensions its wiki lists, Driver-support page: Mesa 25.0 or 25.1,
# NVIDIA 575.51.02) and the 32-bit part of the driver (the game and AIR are 32-bit). Without them AIR on DXVK shows no window at all (seen here
# with no Vulkan driver), so then both stay on WineD3D. Prints "yes (...)" or "no (...)".
import ctypes, glob, json, os, re, subprocess, sys
def elf32(path):
    try:
        with open(path, "rb") as handle:
            head = handle.read(5)
    except OSError:
        return False
    return head[:4] == b"\x7fELF" and head[4] == 1
def ldconfig32():
    names = {}
    for tool in ("ldconfig", "/sbin/ldconfig", "/usr/sbin/ldconfig"):
        try:
            out = subprocess.run([tool, "-p"], capture_output=True, text=True, timeout=10).stdout
        except (OSError, subprocess.SubprocessError):
            continue
        for line in out.splitlines():
            m = re.match(r"\s*(\S+) \(([^)]*)\) => (\S+)", line)
            if m and "x86-64" not in m.group(2) and "64bit" not in m.group(2):
                names.setdefault(m.group(1), []).append(m.group(3))
        break
    return names
def icd_files():
    chosen = os.environ.get("VK_DRIVER_FILES") or os.environ.get("VK_ICD_FILENAMES")
    if chosen:
        return [p for p in chosen.split(":") if p]
    home = os.path.expanduser("~")
    dirs = [os.environ.get("XDG_CONFIG_HOME") or os.path.join(home, ".config")]
    dirs += (os.environ.get("XDG_CONFIG_DIRS") or "/etc/xdg").split(":")
    dirs += ["/etc", os.environ.get("XDG_DATA_HOME") or os.path.join(home, ".local", "share")]
    dirs += (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
    return sorted({f for d in dirs if d for f in glob.glob(os.path.join(d, "vulkan", "icd.d", "*.json"))})
def has32():
    known = None
    for path in icd_files():
        try:
            with open(path, encoding="utf-8") as handle:
                library = json.load(handle)["ICD"]["library_path"]
        except (OSError, ValueError, KeyError, TypeError):
            continue
        if "lvp" in os.path.basename(library):
            continue
        if "/" in library:
            if not os.path.isabs(library):
                library = os.path.join(os.path.dirname(path), library)
            if elf32(library):
                return os.path.basename(path)
            continue
        if known is None:
            known = ldconfig32()
        candidates = known.get(library, [])
        candidates += [os.path.join(d, library) for d in ("/usr/lib32", "/usr/lib/i386-linux-gnu", "/lib/i386-linux-gnu", "/usr/lib")]
        if any(elf32(c) for c in candidates):
            return os.path.basename(path)
    return None
library32 = has32()
if library32 is None:
    print("no (no 32-bit Vulkan driver)"); sys.exit(0)
NEEDED = [b"VK_EXT_depth_clip_enable", b"VK_KHR_maintenance5", b"VK_KHR_maintenance6", b"VK_KHR_load_store_op_none",
          b"VK_EXT_robustness2", b"VK_EXT_transform_feedback"]
try:
    vk = ctypes.CDLL("libvulkan.so.1")
except OSError:
    print("no (no Vulkan loader)"); sys.exit(0)
class App(ctypes.Structure):
    _fields_ = [("sType", ctypes.c_uint32), ("pNext", ctypes.c_void_p), ("name", ctypes.c_char_p), ("version", ctypes.c_uint32),
                ("engine", ctypes.c_char_p), ("engineVersion", ctypes.c_uint32), ("apiVersion", ctypes.c_uint32)]
class Create(ctypes.Structure):
    _fields_ = [("sType", ctypes.c_uint32), ("pNext", ctypes.c_void_p), ("flags", ctypes.c_uint32), ("app", ctypes.POINTER(App)),
                ("layers", ctypes.c_uint32), ("layerNames", ctypes.c_void_p), ("extensions", ctypes.c_uint32), ("extensionNames", ctypes.c_void_p)]
app = App(0, None, b"probe", 1, b"probe", 1, (1 << 22) | (3 << 12))
info = Create(1, None, 0, ctypes.pointer(app), 0, None, 0, None)
instance = ctypes.c_void_p()
if vk.vkCreateInstance(ctypes.byref(info), None, ctypes.byref(instance)) != 0:
    print("no (no Vulkan driver)"); sys.exit(0)
count = ctypes.c_uint32(0)
vk.vkEnumeratePhysicalDevices(instance, ctypes.byref(count), None)
devices = (ctypes.c_void_p * count.value)()
vk.vkEnumeratePhysicalDevices(instance, ctypes.byref(count), devices)
why = "no graphics card"
found = None
for device in devices[:count.value]:
    props = ctypes.create_string_buffer(4096)
    vk.vkGetPhysicalDeviceProperties(ctypes.c_void_p(device), props)
    api, driver, vendor, ident, kind = (int.from_bytes(props.raw[i:i + 4], "little") for i in range(0, 20, 4))
    name = props.raw[20:276].split(b"\0")[0].decode("utf-8", "replace")
    if kind == 4:
        why = "only a CPU renderer (" + name + ")"; continue
    if (api >> 22) & 0x7F == 1 and (api >> 12) & 0x3FF < 3:
        why = name + " offers Vulkan 1.%d" % ((api >> 12) & 0x3FF); continue
    n = ctypes.c_uint32(0)
    vk.vkEnumerateDeviceExtensionProperties(ctypes.c_void_p(device), None, ctypes.byref(n), None)
    raw = ctypes.create_string_buffer(260 * n.value)
    vk.vkEnumerateDeviceExtensionProperties(ctypes.c_void_p(device), None, ctypes.byref(n), raw)
    have = {raw.raw[i * 260:i * 260 + 256].split(b"\0")[0] for i in range(n.value)}
    missing = [e.decode() for e in NEEDED if e not in have]
    if missing:
        why = name + " lacks " + ", ".join(missing); continue
    found = name; break
vk.vkDestroyInstance(instance, None)
print("yes (" + found + ")" if found else "no (" + why + ")")
'

# DIAGNOSTICS: KIT_DRY_RUN=1 prints the Wine commands instead of running them; KIT_CACHE=<dir> takes the downloads from there (checks only).
# Direct3D 9: Proton's wined3d for the prefix (the player tool still deletes the DXVK 2.7.1 file earlier builds put, GameDxvk.cs). KIT_DXVK=1 is a tester switch: every program of the prefix on Proton's own DXVK (never the default).
# The AIR client and the game draw through DXVK 3.2.1 (AMBERLINE_DXVK_D3D9, read by the player tool). KIT_DXVK_D3D9=0 is a tester switch: the
# player tool takes that file away from beside LolClient.exe and the game again, so both are back on WineD3D.
# KIT_GUI=1 (set by the AppImage): the output is zenity --progress input (a number is the bar's percent, a "# " line its text).
GUI="${KIT_GUI:-0}"

say() {
  if [ "$GUI" = 1 ]; then printf '# %s\n' "$*"; else printf '%s\n' "$*"; fi
  if [ -d "$KIT" ]; then printf '%s\n' "$*" >> "$KIT/kit.log"; fi
}

bar() { # bar <percent>: the AppImage's progress bar (nothing in a terminal)
  if [ "$GUI" = 1 ]; then printf '%s\n' "$1"; fi
}

minutes() { # minutes <seconds>: "about 3 min" or "less than a minute"
  if [ "$1" -lt 60 ]; then printf 'less than a minute'; else printf 'about %s min' $((($1 + 30) / 60)); fi
}

watch_download() { # watch_download <pid> <file> <size> <bar from> <bar to> <label>: the bar, the MB and the time left while it runs
  start=$(date +%s)
  while kill -0 "$1" 2> /dev/null; do
    sleep 1
    [ "$GUI" = 1 ] || continue
    got=$(stat -c %s "$2" 2> /dev/null || echo 0)
    if [ "$got" -gt "$3" ]; then got=$3; fi
    bar $(($4 + ($5 - $4) * (got / 1048576) / ($3 / 1048576 + 1)))
    spent=$(($(date +%s) - start))
    left=""
    if [ "$got" -gt 1048576 ] && [ "$spent" -ge 3 ]; then left=", $(minutes $(((($3 - got) / 1024) * spent / (got / 1024))) left)"; fi
    printf '# %s: %s of %s MB%s\n' "$6" $((got / 1048576)) $(($3 / 1048576)) "$left"
  done
}

watch_step() { # watch_step <pid> <bar from> <bar to> <expected seconds> <text>: a step with no size to count; the bar moves with the time
  start=$(date +%s)
  while kill -0 "$1" 2> /dev/null; do
    sleep 1
    [ "$GUI" = 1 ] || continue
    spent=$(($(date +%s) - start))
    step=$((($3 - $2) * spent / $4))
    if [ "$step" -ge $(($3 - $2)) ]; then step=$(($3 - $2 - 1)); fi
    bar $(($2 + step))
    printf '# %s (%s s)\n' "$5" "$spent"
  done
}

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

fetch() { # fetch <url> <file name in dl> <sha256> [<size> <bar from> <bar to> <label>]
  if [ -n "${KIT_CACHE:-}" ] && [ -f "$KIT_CACHE/$2" ]; then
    cp -L "$KIT_CACHE/$2" "$KIT/dl/$2"
  else
    if command -v curl > /dev/null 2>&1; then
      curl -fsSL -o "$KIT/dl/$2" "$1" &
    elif command -v wget > /dev/null 2>&1; then
      wget -q -O "$KIT/dl/$2" "$1" &
    else
      fail "Neither curl nor wget is installed. Install curl from your software center, then try again."
    fi
    pid=$!
    if [ -n "${4:-}" ]; then watch_download "$pid" "$KIT/dl/$2" "$4" "$5" "$6" "$7"; fi
    if ! wait "$pid"; then
      rm -f "$KIT/dl/$2"
      fail "The download did not finish. Check your internet connection, then try again."
    fi
  fi
  if ! printf '%s  %s\n' "$3" "$KIT/dl/$2" | sha256sum -c --status -; then
    rm -f "$KIT/dl/$2"
    fail "A downloaded file did not pass its check. Nothing was installed. Download the setup file again from the invite page."
  fi
}

prefix_busy() { # this prefix's Wine server answers on its socket; Wine names it after the prefix folder's device and inode, always under /tmp
  [ -d "$PREFIX" ] || return 1
  sock="/tmp/.wine-$(id -u)/server-$(printf '%x' "$(stat -L -c '%d' "$PREFIX")")-$(printf '%x' "$(stat -L -c '%i' "$PREFIX")")/socket"
  [ -S "$sock" ] && python3 -I -c 'import socket, sys; socket.socket(socket.AF_UNIX).connect(sys.argv[1])' "$sock" 2> /dev/null
}

wine_run() { # wine_run <program> [arguments]: a Windows path, never a Unix path (a Unix path blocks the console output of .NET programs)
  verb=waitforexitandrun
  if prefix_busy; then verb=run; fi # a second program while this prefix is in use (a Join during a game) must not wait for the game
  if [ "${KIT_DRY_RUN:-0}" = 1 ]; then
    say "DRY: PROTON_VERB=$verb umu-run $*"
    return 0
  fi
  cd "$HOME"
  wined3d=1
  if [ "${KIT_DXVK:-0}" = 1 ]; then wined3d=0; fi
  dxvk_d3d9=$(dxvk_setting)
  AMBERLINE_DXVK_D3D9="$dxvk_d3d9" WINEPREFIX="$PREFIX" GAMEID=umu-default PROTONPATH="$KIT/$PROTON" PROTON_VERB=$verb PROTON_USE_WINED3D=$wined3d PROTON_USE_XALIA=0 \
    WINEDLLOVERRIDES="winemenubuilder.exe=d;d3dx9_39=n,b;d3d9=n,b" python3 "$KIT/umu/umu-run" "$@" >> "$KIT/umu.log" 2>&1
}

dxvk_setting() { # what AMBERLINE_DXVK_D3D9 tells the player tool: off, the Windows path of the checked DXVK file, or nothing (not there)
  if [ "${KIT_DXVK_D3D9:-1}" = 0 ]; then printf 'off'; return 0; fi
  f="$KIT/dxvk-$DXVK_VERSION/d3d9.dll"
  if [ ! -f "$f" ] || ! printf '%s  %s\n' "$DXVK_D3D9_SHA256" "$f" | sha256sum -c --status -; then return 0; fi
  # A card or driver that cannot run DXVK 3.2.1 keeps WineD3D. A file an earlier start put stays (a check that is wrong, for example run
  # where the driver is not visible, must not undo a setup that works); KIT_DXVK_D3D9=0 takes it away.
  probe=$(timeout 20 python3 -I -c "$PY_DXVK" 2> /dev/null || true)
  printf 'dxvk 3.2.1: %s\n' "${probe:-no (the check did not answer)}" >> "$KIT/kit.log"
  case "$probe" in
    yes*) printf 'Z:%s' "$f" | tr / '\\' ;;
    *) ;;
  esac
}

get_dxvk() { # the d3d9.dll of the DXVK archive, once
  if [ -f "$KIT/dxvk-$DXVK_VERSION/d3d9.dll" ]; then return 0; fi
  fetch "$DXVK_URL" dxvk.tar.gz "$DXVK_SHA256"
  rm -rf "$KIT/dl/dxvk"
  mkdir -p "$KIT/dl/dxvk" "$KIT/dxvk-$DXVK_VERSION"
  tar -xzf "$KIT/dl/dxvk.tar.gz" -C "$KIT/dl/dxvk" "dxvk-$DXVK_VERSION/x32/d3d9.dll"
  if ! printf '%s  %s\n' "$DXVK_D3D9_SHA256" "$KIT/dl/dxvk/dxvk-$DXVK_VERSION/x32/d3d9.dll" | sha256sum -c --status -; then
    rm -rf "$KIT/dl/dxvk" "$KIT/dl/dxvk.tar.gz"
    fail "A downloaded file did not pass its check. Nothing was installed. Download the setup file again from the invite page."
  fi
  mv "$KIT/dl/dxvk/dxvk-$DXVK_VERSION/x32/d3d9.dll" "$KIT/dxvk-$DXVK_VERSION/d3d9.dll"
  rm -rf "$KIT/dl/dxvk" "$KIT/dl/dxvk.tar.gz"
}

user_dir() { # user_dir <XDG name> <folder name>: xdg-user-dir answers HOME itself when the user has no setting for it
  d=$(xdg-user-dir "$1" 2> /dev/null || true)
  if [ -z "$d" ] || [ "$d" = "$HOME" ]; then d="$HOME/$2"; fi
  printf '%s' "$d"
}

desktop_dir() {
  user_dir DESKTOP Desktop
}

write_entry() { # write_entry <file> <server name> <server id>
  printf '%s\n' '[Desktop Entry]' 'Type=Application' "Name=$2" "Comment=Start $2" "Exec=sh $KIT_EXEC --shortcut $3" \
    'Icon=applications-games' 'Terminal=false' 'Categories=Game;' > "$1"
}

sync_entries() { # one entry per server (in the menu and on the desktop); the entries of removed servers go
  desk=$(desktop_dir)
  for old in "$APPS"/amberline-"$LINE"-*.desktop "$desk"/amberline-"$LINE"-*.desktop; do
    [ -f "$old" ] || continue
    if [ "$(basename "$old")" != "$SCHEME_FILE" ]; then rm -f "$old"; fi
  done
  mkdir -p "$APPS"
  python3 -I -c "$PY_SERVERS" "$SERVERS" | while read -r id name; do
    write_entry "$APPS/amberline-$LINE-$id.desktop" "$name" "$id"
    if [ -d "$desk" ]; then
      write_entry "$desk/amberline-$LINE-$id.desktop" "$name" "$id"
      chmod +x "$desk/amberline-$LINE-$id.desktop"
      gio set "$desk/amberline-$LINE-$id.desktop" metadata::trusted true 2> /dev/null || true
    fi
  done
  update-desktop-database "$APPS" 2> /dev/null || true
}

servers_state() { # changes with any server.json of the install
  cat "$SERVERS"/*/server.json 2> /dev/null | cksum
}

run_player() { # run_player <program> [arguments]: wine_run, with the entries made as soon as a server is added (a link pasted in the
  # player's window reaches no other step of this script, and wine_run only returns once the game is closed too) and again at the end
  seen=$(servers_state)
  wine_run "$@" &
  player=$!
  while kill -0 "$player" 2> /dev/null; do
    sleep 2
    now=$(servers_state)
    if [ "$now" != "$seen" ]; then
      seen=$now
      sync_entries || true
    fi
  done
  status=0
  wait "$player" || status=$?
  sync_entries || true
  return "$status"
}

write_handler() { # the invite link's scheme (the browser's Join) starts the player with the link
  printf '%s\n' '[Desktop Entry]' 'Type=Application' "Name=$NAME" 'NoDisplay=true' "MimeType=x-scheme-handler/$SCHEME;" \
    "Exec=sh $KIT_EXEC --invite %u" > "$APPS/$SCHEME_FILE"
  update-desktop-database "$APPS" 2> /dev/null || true
  xdg-mime default "$SCHEME_FILE" "x-scheme-handler/$SCHEME" 2> /dev/null || true
}

link_downloads() { # the prefix's Downloads is the user's own, so the player's file dialog finds a downloaded client zip
  down=$(user_dir DOWNLOAD Downloads)
  users="$PREFIX/drive_c/users/steamuser"
  if [ -d "$users" ] && [ -d "$down" ] && [ ! -L "$users/Downloads" ]; then
    rm -rf "$users/Downloads"
    ln -s "$down" "$users/Downloads"
  fi
}

need_app() {
  if [ "${KIT_DRY_RUN:-0}" != 1 ] && [ ! -f "$PREFIX/drive_c/amberline/$APP_FILE" ]; then
    fail "$NAME is not installed for this user. Run this file without options first."
  fi
}

install() {
  command -v python3 > /dev/null 2>&1 || fail "Python 3 is not installed. Install it from your software center, then try again."
  # 3.12: GE-Proton, the Steam Linux Runtime and the prefix (about 2.7 GB, measured 20/12/2026 on the 1.0.0.150 line), then the game and
  # the AIR client (about 6 GB), and room for the client zip when the player takes that instead of the server's files: 14 GB are asked.
  avail=$(df -Pk "$HOME" | awk 'NR == 2 { print $4 }')
  if [ "${avail:-0}" -lt 14680064 ]; then
    fail "There is not enough free space. $NAME needs about 14 GB free in your home folder."
  fi
  say "Linux support is a test. If something goes wrong, run this file with --collect-logs and send the zip."
  say "Installing $NAME for this user in $KIT."
  mkdir -p "$KIT/dl" "$APPS"
  if [ ! -f "$0" ]; then fail "Run this file with sh from its own location."; fi
  if [ "$0" != "$KIT/kit.sh" ]; then cp "$0" "$KIT/kit.sh"; fi
  bar 1
  if [ ! -x "$KIT/umu/umu-run" ]; then
    say "Downloading the files that run Windows programs (about 1 GB). This takes several minutes."
    fetch "$UMU_URL" umu.tar "$UMU_SHA256"
    tar -xf "$KIT/dl/umu.tar" -C "$KIT"
    rm -f "$KIT/dl/umu.tar"
  fi
  if [ ! -d "$KIT/$PROTON" ]; then
    fetch "$PROTON_URL" proton.tar.gz "$PROTON_SHA256" "$PROTON_SIZE" 2 55 "Downloading the files that run Windows programs"
    say "Unpacking the files that run Windows programs."
    bar 56
    tar -xzf "$KIT/dl/proton.tar.gz" -C "$KIT"
    if [ -d "$KIT/$PROTON-x86_64" ]; then mv "$KIT/$PROTON-x86_64" "$KIT/$PROTON"; fi
    rm -f "$KIT/dl/proton.tar.gz"
  fi
  bar 58
  get_dxvk
  bar 60
  fetch "$APP_URL" "$APP_FILE" "$APP_SHA256"
  say "Preparing Windows compatibility. The first time, this downloads the Steam Linux Runtime and takes a few minutes."
  wine_run 'C:\windows\system32\cmd.exe' /c ver > /dev/null &
  pid=$!
  watch_step "$pid" 61 85 240 "Preparing Windows compatibility"
  wait "$pid"
  # umu-run can end without an error when it could not set itself up (no Steam Linux Runtime): a ready prefix has system.reg.
  if [ "${KIT_DRY_RUN:-0}" != 1 ] && [ ! -f "$PREFIX/system.reg" ]; then
    fail "Windows compatibility could not be prepared (the Steam Linux Runtime did not download). Check your internet connection, then try again."
  fi
  mkdir -p "$PREFIX/drive_c/amberline"
  cp "$KIT/dl/$APP_FILE" "$PREFIX/drive_c/amberline/$APP_FILE"
  rm -f "$KIT/dl/$APP_FILE"
  link_downloads
  # A new prefix already holds Wine's own d3dx9_39.dll (it leaves the game's HUD white): only the maker's file counts as installed.
  dll="$PREFIX/drive_c/windows/syswow64/d3dx9_39.dll"
  if [ ! -f "$dll" ] || grep -q 'Wine builtin DLL' "$dll"; then
    say "Adding a runtime file the game needs. This is downloaded from its maker."
    wine_run winetricks -q d3dx9_39 > /dev/null &
    pid=$!
    watch_step "$pid" 86 97 120 "Adding a runtime file the game needs (downloaded from Microsoft)"
    wait "$pid" || true
    if [ "${KIT_DRY_RUN:-0}" != 1 ] && { [ ! -f "$dll" ] || grep -q 'Wine builtin DLL' "$dll"; }; then
      fail "The download did not finish. Check your internet connection, then try again."
    fi
  fi
  # The player's windows ask for Segoe UI, which the compatibility layer does not ship; Arial is shipped and fits.
  bar 98
  wine_run 'C:\windows\system32\reg.exe' add 'HKCU\Software\Wine\Fonts\Replacements' /v 'Segoe UI' /d Arial /f > /dev/null
  write_handler
  sync_entries
  if [ "${KIT_DRY_RUN:-0}" != 1 ]; then
    # The player's first window (its paste box is the fallback when the browser cannot open the link); it runs beside this script
    # and stays open when the terminal is closed (an ignored hang-up stays ignored in the programs it starts).
    # Nothing of it keeps this script's output open (the AppImage's window closes when the output ends).
    (trap '' HUP; run_player "C:\\amberline\\$APP_FILE") < /dev/null > /dev/null 2>&1 &
  fi
  say "Done. The player's window opens in a few seconds. Go back to your browser and choose Join on the invite page."
  if [ "$GUI" = 1 ]; then sleep 5; fi
  bar 100
}

uninstall() {
  size=$(du -sh "$KIT" 2> /dev/null | cut -f1 || true)
  printf 'Remove %s and its game files from this PC? This deletes %s and cannot be undone. Type yes to remove it: ' "$NAME" "${size:-nothing}"
  answer=""
  read -r answer || true
  if [ "$answer" != yes ]; then
    printf '%s\n' "Nothing was removed."
    exit 0
  fi
  desk=$(desktop_dir)
  rm -f "$APPS/$SCHEME_FILE" "$APPS"/amberline-"$LINE"-*.desktop "$desk"/amberline-"$LINE"-*.desktop
  update-desktop-database "$APPS" 2> /dev/null || true
  rm -rf "$KIT"
  printf '%s\n' "$NAME was removed."
}

collect_logs() {
  down=$(user_dir DOWNLOAD Downloads)
  mkdir -p "$down"
  out="$down/amberline-$LINE-logs-$(date +%Y%m%d-%H%M%S).zip"
  count=$(python3 -I -c "$PY_LOGS" "$KIT" "$out")
  say "Wrote $out ($count log files). Send this one file to the person who asked for it."
}

if [ "$(id -u)" -eq 0 ]; then
  fail "Run this as your own user, not as root."
fi

case "${1:-}" in
  "") install ;;
  --invite)
    if [ -z "${2:-}" ]; then fail "Give the invite link after --invite."; fi
    need_app
    run_player "C:\\amberline\\$APP_FILE" --invite "$2"
    ;;
  --shortcut)
    id="${2:-}"
    if ! printf '%s' "$id" | grep -Eq '^[0-9a-f]{16}$'; then fail "Give the server's id after --shortcut."; fi
    need_app
    run_player "C:\\users\\steamuser\\AppData\\Local\\Programs\\$INSTALL\\companion\\Amberline.exe" --shortcut "$id"
    ;;
  --collect-logs) collect_logs ;;
  --uninstall) uninstall ;;
  *) fail "Unknown option: $1. Options: --invite LINK, --shortcut ID, --collect-logs, --uninstall." ;;
esac
