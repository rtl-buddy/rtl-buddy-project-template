#!/usr/bin/env bash
# Fetches the GF180MCU PDK (open_pdks, variant gf180mcuD, every library) that
# the wafer.space example chip builds against, and links it as
#
#   pdk/gf180mcu/                        a ciel PDK root; gf180mcuD/ inside it
#
# With PDK_ROOT set to a ciel PDK root that already holds this version, the
# link points there and nothing is downloaded. Otherwise ciel downloads the
# PDK into pdk/gf180mcu/. ciel is `pip install ciel` (or `uvx ciel`).
# `pdk/` is gitignored.
#
# The version is the one the wafer.space project template pins, so the pads,
# SRAMs and decks match what its precheck expects.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LINK="$ROOT/pdk/gf180mcu"
PDK=gf180mcuD
PDK_COMMIT=2fdf40d5736413bb321c31418462aefc17b919b8

mkdir -p "$ROOT/pdk"
if [ -e "$LINK/$PDK/libs.ref" ]; then
  echo "Already present: $LINK/$PDK"
  exit 0
fi

if [ -n "${PDK_ROOT:-}" ] && [ -d "$PDK_ROOT/ciel/gf180mcu/versions/$PDK_COMMIT/$PDK" ]; then
  echo "Linking $LINK -> $PDK_ROOT"
  ln -sfn "$PDK_ROOT" "$LINK"
  exit 0
fi

if command -v ciel >/dev/null 2>&1; then
  CIEL=(ciel)
elif command -v uvx >/dev/null 2>&1; then
  CIEL=(uvx ciel)
else
  echo "ciel not found: install it with 'pip install ciel', or set PDK_ROOT" >&2
  exit 1
fi
echo "Downloading $PDK at $PDK_COMMIT into $LINK"
"${CIEL[@]}" enable "$PDK_COMMIT" --pdk-root "$LINK" --pdk "$PDK" --include-libraries all
echo "Done."
