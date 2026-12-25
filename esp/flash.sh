#!/usr/bin/env bash
# Flash the already built firmware to the ESP32 and open the serial monitor.
#
# Usage: ./flash.sh [--release] [espflash options...]
#   e.g. ./flash.sh --release --port /dev/ttyUSB0
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

profile=debug
if [[ "${1:-}" == "--release" ]]; then
  profile=release
  shift
fi

firmware="$dir/target/xtensa-esp32-espidf/$profile/halldisplay-esp"
if [[ ! -f "$firmware" ]]; then
  build="cargo build"
  [[ "$profile" == "release" ]] && build+=" --release"
  echo "Firmware not found: $firmware" >&2
  echo "Build it first: nix develop -c $build" >&2
  exit 1
fi

# Use the espflash version pinned by flake.lock, or the installed one without nix
run=()
if command -v nix >/dev/null; then
  run=(nix develop "$dir" -c)
fi

exec "${run[@]}" espflash flash --chip esp32 --monitor "$@" "$firmware"
