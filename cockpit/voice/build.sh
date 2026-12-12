#!/bin/sh
set -eu

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OMEGA_MV="${OMEGA_MV:-$HOME/workspace/omega-mv}"
OMC="${OMC:-$HOME/.local/bin/omc}"
NG_BIN="${NG_BIN:-/tmp/ng-macos}"

mkdir -p "$DIR/bin" /tmp/omega-voice-build

if [ ! -x "$NG_BIN" ]; then
  echo "[voice] building local Omega NG compiler ($NG_BIN)..."
  {
    printf 'target a64macos\n'
    while read -r _ p; do
      cat "$OMEGA_MV/$p"
    done < "$OMEGA_MV/seed/ng/ng.units"
  } | "$OMC" > "$NG_BIN"
  chmod +x "$NG_BIN"
  codesign -s - -f "$NG_BIN" >/dev/null 2>&1
fi

build_one() {
  src="$1"
  out="$2"
  stem="$(basename "$out")"
  { printf '@ng front-ir\n'; cat "$src"; } | "$NG_BIN" > "/tmp/omega-voice-build/$stem.ir"
  { printf '@ng opt\n'; cat "/tmp/omega-voice-build/$stem.ir"; } | "$NG_BIN" > "/tmp/omega-voice-build/$stem.opt.ir"
  { printf '@ng a64 macho\n'; cat "/tmp/omega-voice-build/$stem.opt.ir"; } | "$NG_BIN" > "$out"
  chmod +x "$out"
  codesign -s - -f "$out" >/dev/null 2>&1
  file "$out"
  ls -lh "$out"
}

build_one "$DIR/tts_macos.om" "$DIR/bin/tts-macos"
build_one "$DIR/stt_ondevice_macos.om" "$DIR/bin/stt-macos"
build_one "$DIR/whisper_stt_macos.om" "$DIR/bin/whisper-stt-macos"
build_one "$DIR/kokoro_tts_macos.om" "$DIR/bin/kokoro-tts-macos"
