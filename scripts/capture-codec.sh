#!/usr/bin/env bash
# Save the state of the Realtek ALC274 codec, including its coefficients,
# while audio is playing. This collects information. It does not fix audio.
#
# Usage: ./capture-codec.sh warm|cold [output-directory]
#   warm  you used Restart in Windows and booted straight into Fedora
#   cold  the laptop was fully shut down before booting Fedora
#
# Run it as your normal user. It uses sudo only to read the codec and to
# switch the kernel's dump_coef setting on, then back to its earlier value.
set -euo pipefail

# These two paths can be overridden for testing.
ASOUND_DIR=${ASOUND_DIR:-/proc/asound}
DUMP_COEF=${DUMP_COEF:-/sys/module/snd_hda_codec/parameters/dump_coef}
readonly VENDOR_ID=0x10ec0274 SUBSYSTEM_ID=0x10ec122c

die() { echo "Error: $*" >&2; exit 1; }

usage() { sed -n '2,10s/^# \{0,1\}//p' "$0"; }

player='' original='' tmp=''
stop_player() {
    [[ -n $player ]] || return 0
    kill "$player" 2>/dev/null || true
    wait "$player" 2>/dev/null || true
    player=''
}
cleanup() {
    local status=$?
    trap - EXIT
    stop_player
    if [[ -n $original ]]; then
        echo "$original" | sudo tee "$DUMP_COEF" >/dev/null ||
            echo "Warning: could not restore $DUMP_COEF to $original. A reboot resets it." >&2
    fi
    [[ -z $tmp ]] || rm -f "$tmp"
    exit "$status"
}

# True when the card's analog output is really streaming.
is_playing() { grep -qs 'state: RUNNING' "$card_dir"/pcm0p/sub*/status; }

# Start speaker-test on an ALSA device and check it reaches this card.
play() {
    speaker-test -c 2 -t wav -D "$1" >/dev/null 2>&1 &
    player=$!
    local _
    for _ in {1..10}; do
        sleep 0.5
        is_playing && return 0
        kill -0 "$player" 2>/dev/null || break
    done
    stop_player
    return 1
}

case ${1:-} in
    warm | cold) label=$1 ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac
out_dir=${2:-.}
out=$out_dir/fedora-$label.txt

[[ $EUID -ne 0 ]] || die "run this as your normal user, without sudo, so it can reach your audio session."
command -v speaker-test >/dev/null || die "speaker-test is missing. Install it with: sudo dnf install alsa-utils"
[[ ! -e $out ]] || die "$out already exists. Move or rename it first."
mkdir -p "$out_dir"

codec=''
for file in "$ASOUND_DIR"/card[0-9]*/codec#*; do
    if grep -qsi "^Vendor Id: $VENDOR_ID" "$file"; then
        codec=$file
        break
    fi
done
[[ -n $codec ]] || die "no Realtek ALC274 ($VENDOR_ID) found under $ASOUND_DIR."
card_dir=$(dirname "$codec")
card=${card_dir##*/card}
echo "Found the ALC274 on card $card."
grep -qi "^Subsystem Id: $SUBSYSTEM_ID" "$codec" ||
    echo "Warning: the subsystem ID is not $SUBSYSTEM_ID, so this may be a different model." >&2
[[ -e $DUMP_COEF ]] || die "$DUMP_COEF does not exist, so the coefficients can't be read."

sudo -v || die "sudo access is needed to read the codec."
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "Playing a test sound..."
play default || play "plughw:$card,0" ||
    die "could not play through card $card. Choose the built-in speakers as the output in Settings > Sound, then try again."

heard=unknown
if [[ -t 0 ]]; then
    read -rp "What do you hear? [y = clear sound, s = static, n = nothing] " answer
    case $answer in [Yy]*) heard=yes ;; [Ss]*) heard=static ;; [Nn]*) heard=no ;; esac
fi

original=$(cat "$DUMP_COEF")
echo 1 | sudo tee "$DUMP_COEF" >/dev/null

tmp=$(mktemp)
{
    echo "# Boot type: $label"
    echo "# Sound heard: $heard"
    echo "# Kernel: $(uname -r)"
    echo "# System: $(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown}")"
    echo "# Model: $(cat /sys/class/dmi/id/product_name 2>/dev/null || echo unknown)"
    echo "# Codec file: $codec"
    echo
    sudo cat "$codec"
    echo
    echo "# Mixer settings"
    amixer -c "$card" contents 2>/dev/null || echo "# amixer not available"
} >"$tmp"

is_playing || die "playback stopped during the capture, so nothing was saved. Try again."
grep -q 'Coeff 0x' "$tmp" || die "the kernel did not report any coefficients, so nothing was saved."
cp "$tmp" "$out"
echo "Saved $out"
