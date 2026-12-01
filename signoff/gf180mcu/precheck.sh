#!/usr/bin/env bash
# Runs wafer.space's gf180mcu precheck on one GDS: the external `precheck` check of
# signoff/demo_wafer_space_chip/signoff.yaml.
#
#   precheck.sh <gds> <top> <slot> <dir> <threads> [--cob]
#
# WS_PRECHECK names a checkout of https://github.com/wafer-space/gf180mcu-precheck.
# WS_PRECHECK_VENV names a Python environment with its dependencies (LibreLane,
# klayout, qrcode, pillow); default $WS_PRECHECK/.venv. The precheck also needs
# magic and a KLayout built with Ruby 3 on PATH. It runs on pdk/gf180mcu.
set -euo pipefail

: "${WS_PRECHECK:?set WS_PRECHECK to a checkout of wafer-space/gf180mcu-precheck}"
venv=${WS_PRECHECK_VENV:-$WS_PRECHECK/.venv}
[ -x "$venv/bin/python" ] || { echo "no Python environment at $venv; set WS_PRECHECK_VENV" >&2; exit 2; }

gds=$1 top=$2 slot=$3 dir=$4 threads=$5
shift 5

root=$(cd "$(dirname "$0")/../.." && pwd)
export PDK_ROOT=$root/pdk/gf180mcu PDK=gf180mcuD
# LibreLane starts `python3` itself, so the precheck's environment goes first.
export PATH=$venv/bin:$PATH VIRTUAL_ENV=$venv

cd "$WS_PRECHECK"
exec python precheck.py --input "$gds" --top "$top" --slot "$slot" \
  --dir "$dir" --run-tag precheck --threads "$threads" "$@"
