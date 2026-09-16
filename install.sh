#!/bin/sh
# Install Quest Runner for the current user (no root needed).
#   ./install.sh             install or update
#   ./install.sh --uninstall stop fake games and remove everything
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
BINDIR="$PREFIX/bin"
DATADIR="${XDG_DATA_HOME:-$HOME/.local/share}/quest-runner"
APPDIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
CACHEDIR="${XDG_CACHE_HOME:-$HOME/.cache}/quest-runner"
cd "$(dirname "$0")"

if [ "${1:-}" = "--uninstall" ]; then
    [ -x "$BINDIR/quest" ] && "$BINDIR/quest" clean || true
    rm -f "$BINDIR/quest" "$BINDIR/quest-gui" "$APPDIR/quest-runner.desktop"
    rm -rf "$DATADIR" "$CACHEDIR"
    echo "Quest Runner removed."
    exit 0
fi

missing=""
command -v cc >/dev/null || missing="$missing a C compiler (gcc)"
command -v python3 >/dev/null || missing="$missing python3"
[ "$(uname -m)" = x86_64 ] || { echo "Only x86_64 is supported for now." >&2; exit 1; }
if [ -n "$missing" ]; then
    echo "Missing:$missing" >&2
    exit 1
fi

echo "Building dummy game binary..."
mkdir -p "$DATADIR"
cc -Os -static -nostdlib -fno-stack-protector -fno-asynchronous-unwind-tables -s \
    -o "$DATADIR/dummy" src/dummy.c

install -Dm755 src/quest "$BINDIR/quest"
install -Dm755 src/quest-gui "$BINDIR/quest-gui"
mkdir -p "$APPDIR"
sed "s|@BINDIR@|$BINDIR|" quest-runner.desktop > "$APPDIR/quest-runner.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$APPDIR" 2>/dev/null || true

echo "Installed: $BINDIR/quest, $BINDIR/quest-gui"

if ! python3 -c 'import gi; gi.require_version("Gtk", "4.0"); gi.require_version("Adw", "1")' 2>/dev/null; then
    cat <<'MSG'

The CLI works, but the GUI needs GTK4 + libadwaita for Python:
  Fedora:        sudo dnf install python3-gobject gtk4 libadwaita
  Debian/Ubuntu: sudo apt install python3-gi gir1.2-gtk-4.0 gir1.2-adw-1
  Arch:          sudo pacman -S python-gobject gtk4 libadwaita
MSG
fi
case ":$PATH:" in *":$BINDIR:"*) ;; *) echo "Note: $BINDIR is not in your PATH." ;; esac
