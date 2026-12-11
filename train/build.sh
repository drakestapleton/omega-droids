#!/bin/sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OMC="${OMC:-$HOME/omega-mv/seed/out/omc}"
[ -x "$OMC" ] || OMC="$HOME/.local/bin/omc"
OUT="${OUT_DIR:-$HOME/work/omega-droids-train/bin}"
mkdir -p "$OUT"
for s in run_repair run_synth engine_expert cascade flywheel; do
  "$OMC" < "$ROOT/src/$s.om" > "$OUT/$s.tmp"
  chmod +x "$OUT/$s.tmp"
  mv -f "$OUT/$s.tmp" "$OUT/$s"
done
echo "TRAIN_BUILD_OK out=$OUT"
