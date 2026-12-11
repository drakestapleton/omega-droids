#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OS="$(uname -s)"
ARCH="$(uname -m)"
PORT="${OMEGA_TEST_PORT:-18528}"
STORE="/tmp/omega-cockpit-test-$$.omds"
SERVER_PID=""

cleanup() {
  if [ -n "$SERVER_PID" ]; then
    kill "$SERVER_PID" >/dev/null 2>&1 || true
    wait "$SERVER_PID" >/dev/null 2>&1 || true
  fi
  rm -f "$STORE" "/tmp/omega-cockpit-test-write-$$.txt"
}
trap cleanup EXIT

echo "[test_cockpit] 1. Policy hygiene checks (zero Python/C/node_modules/Web Speech API/CDN)..."
if find "$SCRIPT_DIR/src" "$SCRIPT_DIR/ui" -type f \( -name '*.py' -o -name '*.c' -o -name '*.h' \) | grep -q .; then
  echo "FAIL: found forbidden Python/C source in cockpit" >&2
  exit 1
fi
if [ -d "$SCRIPT_DIR/node_modules" ] || [ -d "$SCRIPT_DIR/ui/node_modules" ]; then
  echo "FAIL: forbidden node_modules in cockpit" >&2
  exit 1
fi
if grep -rnE 'webkitSpeechRecognition|SpeechRecognition|speechSynthesis|fonts\.googleapis|cdn\.jsdelivr|unpkg\.com' "$SCRIPT_DIR/ui" >/dev/null 2>&1; then
  echo "FAIL: found forbidden browser cloud speech API or external CDN in cockpit/ui" >&2
  exit 1
fi
echo "PASS hygiene"

echo "[test_cockpit] 2. Build & omega-inspector --strict..."
sh "$SCRIPT_DIR/build.sh"

if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  HUB="$SCRIPT_DIR/bin/omega-studio-hub-macos"
else
  HUB="$SCRIPT_DIR/bin/omega-studio-hub-linux-aarch64"
fi

echo "[test_cockpit] 3. Built-in loopback selftest (OMEGA_COCKPIT_TEST=1)..."
rm -f "$STORE"
OMEGA_COCKPIT_TEST=1 OMEGA_PORT="$((PORT + 1))" OMEGA_STORE_PATH="$STORE" OMEGA_UI_DIR="$SCRIPT_DIR/ui" "$HUB"
rm -f "$STORE"

if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  echo "[test_cockpit] 4. Native macOS AppKit launcher check (OMEGA_HUD_CHECK=1)..."
  OMEGA_HUD_CHECK=1 "$SCRIPT_DIR/bin/omega-studio-app-macos"
fi

echo "[test_cockpit] 5. Live HTTP + SSE + Negative Controls on 127.0.0.1:$PORT..."
OMEGA_PORT="$PORT" OMEGA_STORE_PATH="$STORE" OMEGA_UI_DIR="$SCRIPT_DIR/ui" "$HUB" >/tmp/omega-cockpit-srv-$$.log 2>&1 &
SERVER_PID=$!

# Wait for server readiness (static / avoids remote LAN probe latency)
i=0
while [ "$i" -lt 30 ]; do
  if curl -sS --max-time 2 "http://127.0.0.1:$PORT/" >/dev/null 2>&1; then
    break
  fi
  sleep 0.1
  i=$((i + 1))
done

# Positive: health & UI assets
HEALTH="$(curl -sS --max-time 6 "http://127.0.0.1:$PORT/api/v1/health")"
echo "$HEALTH" | grep -q '"backend":"pure-om-2"'
echo "$HEALTH" | grep -q '"tinystories_blocked":true'
for asset in "/" "/studio.css" "/app.mjs" "/stage.mjs" "/voice.mjs" "/tasks.mjs"; do
  code="$(curl -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT$asset")"
  if [ "$code" != "200" ]; then
    echo "FAIL: asset $asset returned HTTP $code" >&2
    exit 1
  fi
done
echo "PASS positive health + static UI assets"

# Negative control 1: Path traversal -> 403
c_trav="$(curl -sS --path-as-is -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/../etc/passwd")"
if [ "$c_trav" != "403" ]; then
  echo "FAIL: path traversal expected 403, got $c_trav" >&2
  exit 1
fi
c_trav2="$(curl -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/%2e%2e/etc/passwd")"
if [ "$c_trav2" != "403" ]; then
  echo "FAIL: encoded path traversal expected 403, got $c_trav2" >&2
  exit 1
fi
echo "PASS negative control: path traversal -> 403"

# Negative control 2: Malformed JSON -> 400
c_badj="$(curl -sS -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' -d '{broken_json' "http://127.0.0.1:$PORT/api/v1/tasks/create")"
if [ "$c_badj" != "400" ]; then
  echo "FAIL: malformed JSON expected 400, got $c_badj" >&2
  exit 1
fi
echo "PASS negative control: malformed JSON -> 400"

# Negative control 3: OMCG01 blocked writes -> 403
for badpath in "/boot/efi/EFI/boot.efi" "/etc/passwd" "../escape.txt" "/Users/drakestapleton/workspace/omega-mv/seed/omc/omc.om" "/tmp/evil.sp2"; do
  c_guard="$(curl -sS -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' -d "{\"path\":\"$badpath\",\"content\":\"x\"}" "http://127.0.0.1:$PORT/api/v1/write")"
  if [ "$c_guard" != "403" ]; then
    echo "FAIL: OMCG01 expected 403 for $badpath, got $c_guard" >&2
    exit 1
  fi
done
echo "PASS negative control: OMCG01 blocked writes -> 403 (5/5)"

# Positive: OMDS01 task lifecycle (create -> step -> reply -> approve -> undo)
CR="$(curl -sS -X POST -H 'Content-Type: application/json' -d '{"title":"Repair omc error 16 in test.om"}' "http://127.0.0.1:$PORT/api/v1/tasks/create")"
echo "$CR" | grep -q '"ok":true'
echo "$CR" | grep -q '"store":"OMDS01"'
NEW_ID="$(echo "$CR" | sed -n 's/.*"id":\([0-9]*\).*/\1/p')"
curl -sS -X POST -H 'Content-Type: application/json' -d "{\"id\":$NEW_ID}" "http://127.0.0.1:$PORT/api/v1/tasks/step" | grep -q '"ok":true'
curl -sS -X POST -H 'Content-Type: application/json' -d "{\"id\":$NEW_ID,\"text\":\"Verified clean\"}" "http://127.0.0.1:$PORT/api/v1/tasks/reply" | grep -q '"ok":true'
curl -sS -X POST -H 'Content-Type: application/json' -d "{\"id\":$NEW_ID}" "http://127.0.0.1:$PORT/api/v1/tasks/approve" | grep -q '"undo":"OMBTJ01"'
curl -sS -X POST -H 'Content-Type: application/json' -d "{\"id\":$NEW_ID}" "http://127.0.0.1:$PORT/api/v1/tasks/undo" | grep -q '"ok":true'
head -n 1 "$STORE" | grep -q '^OMDS01$'
echo "PASS positive OMDS01 task lifecycle + OMBTJ01 undo (id=$NEW_ID)"

# Positive: Live omega-inspector endpoint
if [ -x "$HOME/.local/bin/omega-inspector" ]; then
  INSP="$(curl -sS -X POST -H 'Content-Type: application/json' -d "{\"path\":\"$SCRIPT_DIR/src/coordinator.om\"}" "http://127.0.0.1:$PORT/api/v1/inspect")"
  echo "$INSP" | grep -q 'CLEAN'
  echo "PASS positive live /api/v1/inspect -> CLEAN"
fi

# Positive: SSE /api/v1/stream
SSE_OUT="$(curl -sS -N --max-time 2 "http://127.0.0.1:$PORT/api/v1/stream" || true)"
echo "$SSE_OUT" | grep -q '^event: state'
echo "PASS positive SSE /api/v1/stream"

# Positive: Local on-device voice bridge (silent --dry-run & --list-voices check, zero audible playback)
if [ "$OS/$ARCH" = "Darwin/arm64" ] && [ -x "$SCRIPT_DIR/voice/bin/tts-macos" ]; then
  VOICES_R="$(curl -sS "http://127.0.0.1:$PORT/api/v1/voice/voices")"
  echo "$VOICES_R" | grep -q '"ok":true'
  echo "$VOICES_R" | grep -q '"selected":"com.apple.'
  TTS_R="$(curl -sS -X POST -H 'Content-Type: application/json' -d '{"text":"Omega Studio cockpit check","voice":"Samantha","dry_run":true}' "http://127.0.0.1:$PORT/api/v1/voice/tts")"
  echo "$TTS_R" | grep -q '"on_device":true'
  echo "$TTS_R" | grep -q '"ok":true'
  echo "PASS positive /api/v1/voice/voices + /api/v1/voice/tts (silent --dry-run) -> ok=true on_device=true"
fi

rm -f "/tmp/omega-cockpit-srv-$$.log"
echo "OMEGA_COCKPIT_GATE PASS (os=$OS arch=$ARCH)"
