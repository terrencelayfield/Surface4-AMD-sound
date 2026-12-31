#!/usr/bin/env bash
# Install the surface-audio beta. This adds one command and changes no audio
# settings until you run "surface-audio test" and choose to keep the result.
set -euo pipefail

ASOUND_DIR=${ASOUND_DIR:-/proc/asound}
BIN_DIR=${BIN_DIR:-/usr/local/bin}
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

[[ $EUID -ne 0 ]] || { echo "Run this as your normal user, without sudo. It asks for sudo when needed." >&2; exit 1; }

if ! grep -qsi '^Subsystem Id: 0x10ec122c' "$ASOUND_DIR"/card[0-9]*/codec#*; then
    echo "This laptop doesn't have the Surface Laptop 4 (AMD) audio chip (subsystem 10ec122c), so nothing was installed." >&2
    exit 1
fi

if ! command -v hda-verb >/dev/null || ! command -v speaker-test >/dev/null; then
    echo "Installing alsa-tools and alsa-utils..."
    sudo dnf install -y alsa-tools alsa-utils
fi

sudo install -D -m 0755 "$here/bin/surface-audio" "$BIN_DIR/surface-audio"
echo "Installed surface-audio $(cat "$here/VERSION"). No audio settings have changed yet."
echo "Next, shut down fully, start again, and run: surface-audio test"
