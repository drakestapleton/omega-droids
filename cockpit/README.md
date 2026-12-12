# Omega Studio — 2-Pane Droid Cockpit (`cockpit/`)

**What this unlocks:** Instead of staring at empty chat bubbles and a cluttered left sidebar, Omega Studio opens into a calm **2-pane mission stage**: on the left (~65%, resizable), your Live Stage projects active droid figures — interactive training charts, side-by-side `.om` diffs with live `omega-inspector` diagnostics, Lean 4 proof matrices ([`../docs/proofs/README.md`](../docs/proofs/README.md): `69/69` theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 15/15 PASS`), sandboxed HTML previews, or a 60fps Ambient Droid Constellation. On the right (~35%, resizable), a tactile Droid Task & Approvals Rail lets you type one line (`+ Add a task`) to dispatch droids immediately, watch real 6-stage deterministic progress bars, and rapid-fire review & approve with `OMCG01` safety guardrails and `OMBTJ01` undo.

**The everyday analogy:** Think of a flight deck where the main glass display always shows the live instrument or chart for whatever maneuver you click, while a compact checklist rail on the right lets you dispatch, inspect, and check off work without ever losing sight of the stage.

---

## Architecture (100% Pure Seeded OM-2 Backend + Vanilla ESM Frontend)

| Layer | Implementation | Key Properties |
|---|---|---|
| **Hub Backend (`cockpit/src/`)** | `mac_control.om` (Darwin ARM64) · `hub_main.om` (Linux AArch64) · `task_store.om` · `droid_bridge.om` · `coordinator.om` · `dispatcher.om` · `hub_http.om` | Dual-target `a64macos` (Omega NG Mach-O) + `a64linux` (static ELF via `omc`). Non-blocking live auto-dispatch worker streams Stages 1–6 over SSE, stages verified `.om` diffs, logs Qwen4 rescues to `~/.local/share/omega-droids/flywheel/live_rescues.omds`, and enforces `OMCG01` apply + `OMBTJ01` byte-exact undo. Zero C, zero Python, zero Node, zero `node_modules`. Passes `omega-inspector scan --strict` (`0` hazards). |
| **Native macOS Launcher** | `cockpit/src/studio_app_macos.om` | Native Apple Silicon ARM64 Mach-O AppKit window (`OMEGA_HUD_CHECK=1` verified, zero Electron). |
| **On-Device Voice (`cockpit/voice/`)** | Auto-prefers pure-OM `whisper-stt-macos` & `kokoro-tts-macos` when present, with clean fallback to `stt-macos` (`SFSpeechURLRecognitionRequest`, `requiresOnDeviceRecognition=YES`) & `tts-macos` (`AVSpeechSynthesizer`) | Zero Chrome Web Speech API, zero cloud audio telemetry. Browser captures local 16 kHz mono WebAudio PCM WAV and posts to `127.0.0.1 /api/v1/voice/stt`. |
| **Frontend (`cockpit/ui/`)** | `index.html`, `studio.css`, `app.mjs`, `stage.mjs`, `voice.mjs`, `tasks.mjs` | Pure vanilla HTML/CSS/ESM/Canvas, zero trackers, zero external CDNs, mouse-first controls, built-in `?` tutorial with 1-click presets. |
| **Persistence & Safety** | `OMDS01` append-only store · `OMBTJ01` undo journal · `OMCG01` write guardrails | Refuses path traversal (`403`), malformed JSON (`400`), and forbidden writes (`/boot/efi`, `efivars`, `.git/`, `omega-mv`, `.sp2`, `:18097` TinyStories -> `403`). |

---

## Build, Verify & Run

```sh
# 1. Build dual-target hub binaries + native macOS AppKit launcher + strict omega-inspector scan
sh cockpit/build.sh

# 2. Run full verification suite (hygiene, loopback selftest, positive & negative HTTP/SSE/OMCG01/voice controls)
sh cockpit/test_cockpit.sh

# 3. Launch the pure-OM2 hub locally on http://127.0.0.1:18520/
cockpit/bin/omega-studio-hub-macos
# (On DGX Spark AArch64 Linux: cockpit/bin/omega-studio-hub-linux-aarch64)

# 4. Optional native macOS ARM64 AppKit launcher
OMEGA_OPEN_BROWSER=1 cockpit/bin/omega-studio-app-macos
```

### Environment Variables
| Variable | Default | Purpose |
|---|---|---|
| `OMEGA_PORT` | `18520` | Loopback HTTP/SSE bind port (`127.0.0.1`) |
| `OMEGA_UI_DIR` | `cockpit/ui` | Directory serving static vanilla ESM UI |
| `OMEGA_STORE_PATH` | `/tmp/omega-cockpit-tasks.omds` | Append-only `OMDS01` task store + `OMBTJ01` undo log |
| `OMEGA_ROUTER_PORT` | `18090` | Spark `omega-router` (`qwen4-35b-a3b-nvfp4`, `B=8` mux) |
| `OMEGA_FLEET_PORT` | `18500` | Spark `fleetd` (`/api/v1/graph`) |
| `OMEGA_DROID_PORT` | `18098` | Spark CPU droid server (`omega-llm-15.8m-om2.ck`, zero `:18097` TinyStories) |
| `OMEGA_STT_BIN` / `OMEGA_TTS_BIN` | `cockpit/voice/bin/{stt,tts}-macos` | Pure-OM on-device macOS voice binaries |
| `OMEGA_COCKPIT_TEST` | unset | Set `1` to run built-in loopback self-test and exit |
| `OMEGA_HUD_CHECK` | unset | Set `1` on `omega-studio-app-macos` for headless AppKit check |

---

## Honest Attribution & Negative Controls
- **Honest worker attribution:** Every task is tagged accurately as `Droid`, `Tier-0`, or `Qwen4` — never faking droid credit.
- **Zero TinyStories:** `:18097` and `omega-v2.ck` are permanently blocked.
- **Verified negative controls (`test_cockpit.sh`):**
  - `GET /../etc/passwd` & `/%2e%2e/etc/passwd` -> `HTTP 403`
  - `POST /api/v1/tasks/create` malformed JSON -> `HTTP 400`
  - `POST /api/v1/write` to `/boot/efi/EFI/boot.efi`, `/etc/passwd`, `../escape.txt`, `omega-mv/...`, `evil.sp2` -> `HTTP 403` (`OMCG01`)
  - `POST /api/v1/tasks/apply` to forbidden targets (`/boot/efi/EFI/boot.efi`, `omega-mv/...`) -> `HTTP 403` (`OMCG01`)
  - `POST /api/v1/tasks/apply` on unverified/broken `.om` patch -> `HTTP 400` (`patch_verification_failed`, file untouched)
- **Verified live daily-driver dispatch (`test_cockpit.sh`):**
  - Deliberately broken `.om` file -> `POST /api/v1/tasks/create` -> non-blocking worker streams Stages 1–6 over SSE -> real `omc` (`rc=0`) + `omega-inspector --strict` (`CLEAN`) -> `POST /api/v1/tasks/apply` writes verified patch under `OMCG01` -> `POST /api/v1/tasks/undo` restores exact original file SHA-256 byte-for-byte (`OMBTJ01`).
