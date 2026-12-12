# Sovereign Natural Pure-Omega Voice (`cockpit/voice`)

Talk to Omega Studio and hear natural neural speech on your MacBook with **zero cloud APIs, zero Apple Speech TCC popups, zero robotic voices, and zero Python/C/Obj-C runtime wrappers**. Both the **Kokoro-82M neural speech synthesizer** and the **Whisper-tiny.en speech recognizer** compile straight from Pure Seeded Omega (`.om`) to tiny native Apple Silicon ARM64 Mach-O binaries (`146 KB` and `114 KB`) linking only `/usr/lib/libSystem.B.dylib`.

Existing macOS framework fallbacks ([`tts_macos.om`](tts_macos.om) and [`stt_ondevice_macos.om`](stt_ondevice_macos.om)) remain intact alongside the new neural binaries.

## Architecture & Binaries

| Binary | Source | Linked dylibs (`otool -L`) | Model | Inspector (`--strict`) |
|---|---|---|---|---|
| `bin/kokoro-tts-macos` (`146 KB`) | [`kokoro_tts_macos.om`](kokoro_tts_macos.om) | `/usr/lib/libSystem.B.dylib` only (lazy `dlopen` of `AudioToolbox` ONLY when `--play` is passed) | Apache-2.0 Kokoro-82M F32 (`81.7M` params: 12-layer ALBERT PLBERT + TextEncoder + BiLSTM ProsodyPredictor + 4-stage AdaINResBlk Decoder + 9-harmonic Hn-NSF SineGen + iSTFTNet 24 kHz) | `rc=0 CLEAN` (`0` hazards) |
| `bin/whisper-stt-macos` (`114 KB`) | [`whisper_stt_macos.om`](whisper_stt_macos.om) | `/usr/lib/libSystem.B.dylib` only | MIT `openai/whisper-tiny.en` F32 (`37.8M` params: 16/24 kHz WAV -> Hann STFT + 80-bin Slaney log-Mel -> Conv1D -> 4-layer Encoder -> 4-layer KV-cached Decoder -> GPT-2 BPE detokenizer) | `rc=0 CLEAN` (`0` hazards) |
| `bin/tts-macos` (`82 KB`) | [`tts_macos.om`](tts_macos.om) | `/usr/lib/libSystem.B.dylib` | macOS `AVSpeechSynthesizer` fallback | `rc=0 CLEAN` (`0` hazards) |
| `bin/stt-macos` (`66 KB`) | [`stt_ondevice_macos.om`](stt_ondevice_macos.om) | `/usr/lib/libSystem.B.dylib` | macOS `SFSpeechRecognizer` fallback | `rc=0 CLEAN` (`0` hazards) |

## Build

```sh
sh cockpit/voice/build.sh
```

Compiles all four `.om` programs via local Omega NG (`/tmp/ng-macos`: `@ng front-ir` -> `@ng opt` -> `@ng a64 macho`) and ad-hoc signs with `codesign -s - -f`. Compiled binaries under `cockpit/voice/bin/` and model weights under `~/.local/share/omega-voice/` are never committed to git.

## CLI Contract

### Pure-OM Whisper STT (`cockpit/voice/bin/whisper-stt-macos`)
- `whisper-stt-macos <wav_path>` (or `OMEGA_VOICE_WAV=<wav_path>`): reads 16-bit PCM or 32-bit float mono/stereo WAV (auto-resampling 24 kHz / arbitrary rates to 16 kHz), runs full offline Whisper inference, prints UTF-8 transcript + `\n` to stdout, `rc=0`.
- `OMEGA_VOICE_CHECK=1 whisper-stt-macos`: silent self-test validating safetensors header/tensor ranges + `vocab.json`, `rc=0`.
- `OMEGA_WHISPER_DIR=<dir>`: optional weights directory override (defaults to `~/.local/share/omega-voice/whisper`).
- **Negative controls:** missing/unreadable file or args `rc=2`; invalid/unsupported WAV header `rc=3`; missing/corrupt/truncated weights or vocab `rc=5`.

### Pure-OM Kokoro-82M Neural TTS (`cockpit/voice/bin/kokoro-tts-macos`)
- `kokoro-tts-macos --list-voices`: prints installed Kokoro voices in `qual\tlang\tname\tid` TSV format + `# SELECTED:` line (`rc=0`).
- `kokoro-tts-macos [--voice <id>] [--out <wav_path>] [--play] [--dry-run] [--file <txt_path> | <text...>]` (also reads `OMEGA_VOICE_TEXT` / `OMEGA_VOICE_ID`):
  - **Silent by default:** `--out <wav_path>` writes a 24 kHz 16-bit mono PCM WAV silently with zero speaker playback.
  - `--play`: plays audio via `AudioToolbox` `AudioQueue` **only** when explicitly passed.
  - `--dry-run`: validates weights, voice pack, and English->IPA token count silently (`TTS_DRY_RUN ...`, `rc=0`).
  - `OMEGA_VOICE_CHECK=1 kokoro-tts-macos`: silent self-test validating safetensors + `af_heart` voice pack (`rc=0`).
- `OMEGA_KOKORO_DIR=<dir>`: optional weights directory override (defaults to `~/.local/share/omega-voice/kokoro`).
- **Negative controls:** missing args or unreadable `--file` `rc=2`; unknown voice `rc=3`; WAV write failure `rc=4`; missing/corrupt/truncated weights or voice pack `rc=5`.

## Offline Model Weights (Outside Git)

Store public weights under `~/.local/share/omega-voice/{whisper,kokoro}/`:

```sh
mkdir -p ~/.local/share/omega-voice/whisper ~/.local/share/omega-voice/kokoro/voices
curl -fL -o ~/.local/share/omega-voice/whisper/model.safetensors https://huggingface.co/openai/whisper-tiny.en/resolve/main/model.safetensors
curl -fL -o ~/.local/share/omega-voice/whisper/vocab.json https://huggingface.co/openai/whisper-tiny.en/resolve/main/vocab.json
curl -fL -o ~/.local/share/omega-voice/whisper/config.json https://huggingface.co/openai/whisper-tiny.en/resolve/main/config.json
curl -fL -o ~/.local/share/omega-voice/whisper/preprocessor_config.json https://huggingface.co/openai/whisper-tiny.en/resolve/main/preprocessor_config.json

curl -fL -o ~/.local/share/omega-voice/kokoro/kokoro-v1_0.safetensors https://huggingface.co/prince-canuma/Kokoro-82M/resolve/main/kokoro-v1_0.safetensors
curl -fL -o ~/.local/share/omega-voice/kokoro/config.json https://huggingface.co/prince-canuma/Kokoro-82M/resolve/main/config.json
for v in af_heart af_bella af_alloy af_aoede am_adam am_michael bf_emma bm_george; do
  curl -fL -o ~/.local/share/omega-voice/kokoro/voices/${v}.safetensors https://huggingface.co/prince-canuma/Kokoro-82M/resolve/main/voices/${v}.safetensors
done
```

### Pinned Asset SHA-256 Digests

| File | License | Size | SHA-256 |
|---|---|---:|---|
| `whisper/model.safetensors` | MIT | 151,060,136 B | `db59695928ded6043adaef491a53ef4e12da9611184d77c53baa691a60b958ad` |
| `whisper/vocab.json` | MIT | 798,156 B | `3ba3c3109ff33976c4bd966589c11ee14fcaa1f4c9e5e154c2ed7f99d80709e7` |
| `whisper/config.json` | MIT | 1,937 B | `b5366317df280f79e6cc366f259f379674f81a8721d458acf2e00680ccb10b1d` |
| `whisper/preprocessor_config.json` | MIT | 184,990 B | `9b5cd03a36fbb8a627c64d98a5b5b126ead95a77720723944487311f0110b666` |
| `kokoro/kokoro-v1_0.safetensors` | Apache-2.0 | 327,115,152 B | `4e9ecdf03b8b6cf906070390237feda473dc13327cb8d56a43deaa374c02acd8` |
| `kokoro/config.json` | Apache-2.0 | 2,351 B | `5abb01e2403b072bf03d04fde160443e209d7a0dad49a423be15196b9b43c17f` |
| `kokoro/voices/af_heart.safetensors` | Apache-2.0 | 522,339 B | `4e40b08984cd84a86b4d07960939bd85bb6b3747dd747b7de48dca3aaeab37ca` |
| `kokoro/voices/af_bella.safetensors` | Apache-2.0 | 522,339 B | `a18024b9332f5ff217c7f604cbe94449a3ca51c3b8d85500e31cd3cbdc4ef6ce` |
| `kokoro/voices/af_alloy.safetensors` | Apache-2.0 | 522,339 B | `7997b001760bbcb624594dc0baf1ac9a2c7aacfb45c158dbf63daf8c245182bc` |
| `kokoro/voices/af_aoede.safetensors` | Apache-2.0 | 522,339 B | `fce9bf78661a0444ca333f5687183d850bfb73b71c67f2678dd5ddb3ac3a96d2` |
| `kokoro/voices/am_adam.safetensors` | Apache-2.0 | 522,339 B | `1dff8c742132e77fcee65886ede701eeed36de8d36a055f07c1bd2598c9228ce` |
| `kokoro/voices/am_michael.safetensors` | Apache-2.0 | 522,339 B | `19a8661430456e2bbf0a68b52fa9b49678bb0fb7418619f868df77921f5aa43c` |
| `kokoro/voices/bf_emma.safetensors` | Apache-2.0 | 522,339 B | `ed92055e1ed96f2a0b4a52b76956dcfd76627bd548c33801743a62c0817dec01` |
| `kokoro/voices/bm_george.safetensors` | Apache-2.0 | 522,339 B | `a3a6682cde622e7aee35597b91947fa018f78be101a97587a100effe227e5a21` |

## Verified Closed-Loop Proof (Apple M2, 8-Core CPU, Zero Network, Zero Audible Playback)

Each sentence was synthesized silently to a 24 kHz PCM WAV with `kokoro-tts-macos` (`SHA-256 80d3e9cbb69e4f3fd147cf779c04426f833217e777c91c40ce50d8f9e670b513`) and transcribed offline from that exact WAV with `whisper-stt-macos` (`SHA-256 ef5e25a6c07cf3f40f4eb1a2fee8d278439791bbcaffbca0d42de49f79519fce`):

| # | Voice | Input Sentence | WAV Metrics (24 kHz PCM16) | TTS Time (RTF) | Offline Whisper Transcript | STT Time (30s RTF) | WER |
|---|---|---|---|---:|---|---:|---:|
| 1 | `af_heart` | `Hello world. All systems are online and ready.` | `84,600` samp (`3.525s`), RMS `0.0439`, peak `0.3040`, ZCR `1317 Hz` | `43.83s` (`12.43x`) | `Hello World! All systems are online and ready.` | `10.22s` (`0.341x`) | **0.0%** (8/8) |
| 2 | `am_michael` | `Omega droids running pure native code on Apple Silicon.` | `106,800` samp (`4.450s`), RMS `0.0349`, peak `0.2825`, ZCR `1200 Hz` | `50.63s` (`11.38x`) | `Omega Droids running pure native code on Apple Silicon.` | `9.74s` (`0.325x`) | **0.0%** (9/9) |
| 3 | `af_bella` | `Every local voice check passed with zero cloud network.` | `98,400` samp (`4.100s`), RMS `0.0465`, peak `0.3549`, ZCR `1710 Hz` | `47.61s` (`11.61x`) | `Every local voice check passed with zero cloud network.` | `9.80s` (`0.327x`) | **0.0%** (9/9) |

**Aggregate closed-loop accuracy:** **26 / 26 words matched (`0.0% WER`)** across three distinct Kokoro-82M voices, 100% offline, zero Python/C/BLAS, zero Apple Speech TCC popups, zero audible playback during tests.
