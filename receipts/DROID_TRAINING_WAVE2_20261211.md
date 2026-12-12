# Autonomous Droid Training, Live Dispatch, Neural Voice & Router Wave 2 Receipt (`2026-12-11`)

- **Verdict:** **`FULL_WORKLOAD_GPU_PASS`** (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `gemm_shape=16384x384x384`, `model=ollm-15.8m-om2`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `PID_PRE=198589 == PID_POST=198589`)
- **Hardware & VFIO Boot:** NVIDIA DGX Spark GB10 (`000f:01:00.0`, PCI `10de:2e12`, GB20B / SM121, 48 SMs, ARM SMMUv3 `IOMMU group 20`, Linux `7.0.0-1019-nvidia`), `DGX OS GNU/Linux (Omega VFIO IORT Initrd M2)` (`direct-relaxable`, zero UEFI/NVRAM/SPI touch), `omega-vfio-compute-32g-v6 36 --reflex` (`PID=198589`, `gb10-vfio-guard --check-only`: `HEALTHY magic=ok fault=0x00000000 pre_tv=0`).
- **Disclosed Firmware:** Uses NVIDIA read-only RSA-signed GSP microcode loaded strictly from pure-`.om` userspace over `vfio-pci` (`NVIDIA_MODS=0`).
- **Zero-Leakage & Hygiene:** 100% Pure Seeded Omega (`OM-2`), `omega-inspector scan --strict` `rc=0 CLEAN` (`0` hazards) across all Wave 2 `.om` units, zero binary checkpoints/weights/tokens in git, zero copied AGPL benchmark files, `train/suites/SHA256SUMS.txt` `9/9 OK`, `SEENSUM tasks 165 seen 0` verified across all Wave 2 training and validation corpora.

## 1. Workstream #1 — Live Daily-Driver Dispatch in Omega Studio Cockpit (`cockpit/`)

Independently audited PASS on both macOS ARM64 (`a64macos`) and DGX Spark Linux (`a64linux`):

- **Pure-OM-2 Backend (`cockpit/src/{dispatcher,task_store,droid_bridge,coordinator,hub_http}.om`):** `omega-inspector scan --strict` **8/8 `.om` units CLEAN** (`rc=0`, `0` hazards; `dispatcher.om` `max_regs=11`).
  - Dual-target binaries (final Wave 2 Stage Chart + Kokoro/Whisper build): `omega-studio-hub-macos` (`sha256=ed2732e97eb1096614b32eb2a505f2b79f850daa48ef37e6c6f99586ce420ee2`), `omega-studio-hub-linux-aarch64` (`sha256=66c2052b2b5decb726ee135834fe9bc624dcaca0b7a55d1ca34abb8c98fefa18`).
  - `/api/v1/state` `benchmarks`/`rounds` and seeded Stage cards serve the verified Wave 2 Repair-500 (`62.0%`/`75.4%`), Synth-300 (`38.7%`/`52.3%`), Cascade (`63.3%`/`56.0%`), `bench165` (`22/165`), `repair.sp2` (`f92a3626...`), and `synth.sp2` (`18144315...`) numbers, with `probes.stt_engine = "whisper-stt-macos"` and `probes.tts_engine = "kokoro-tts-macos"` active automatically.
  - Non-blocking forked worker on `POST /api/v1/tasks/create` & `POST /api/v1/voice/turn` streams real Stages 1–6 over SSE `/api/v1/stream`, queries Spark `:18098` Droid / `:18500` `fleetd` -> escalates to Spark `:18090` Qwen4 (`qwen4-35b-a3b-nvfp4`, logging verified Qwen4 rescues to `~/.local/share/omega-droids/flywheel/live_rescues.omds`) -> Tier-0 compiler-guided repair on standby, verifying every patch with real `omc` + `omega-inspector scan --strict`.
  - `POST /api/v1/tasks/apply` enforces `OMCG01` write guardrails + fresh `omc`/`omega-inspector` re-check + `OMBTJ01` backup; `POST /api/v1/tasks/undo` restores exact original bytes (`sha256=60684c26...`).
  - Voice bridge prefers `cockpit/voice/bin/{whisper-stt-macos,kokoro-tts-macos}` with automatic default-voice retry on `rc=3` and fallback to `tts-macos`/`stt-macos` on `rc=5`.
- **Verification Gates (`cockpit/test_cockpit.sh`):**
  - macOS ARM64: `OMEGA_COCKPIT_GATE PASS (os=Darwin arch=arm64)` (positive auto-dispatch -> apply -> `omc rc=0` + `CLEAN` -> undo exact SHA-256; negative controls: traversal `403`, malformed JSON `400`, `OMCG01` write `403` `5/5`, `OMCG01` apply `403` `2/2`, broken patch apply refused `400` file untouched; Chrome DOM verified `origSha === restoredSha`, `0` console errors).
  - DGX Spark AArch64: `OMEGA_COCKPIT_GATE PASS (os=Linux arch=aarch64)`.

## 2. Workstream #2 — Sovereign Natural Pure-OM Voice on Apple Silicon (`cockpit/voice/`)

100% Pure Seeded `OM-2` Kokoro-82M neural TTS + Whisper-tiny.en on-device STT (zero network, zero Apple Speech TCC popups, zero audible playback during tests), independently audited PASS:

- **Compiled Mach-O Binaries (`sh cockpit/voice/build.sh`, `codesign -v` OK, `otool -L`: `/usr/lib/libSystem.B.dylib` only, `omega-inspector scan --strict` `rc=0 CLEAN`):**
  - `whisper-stt-macos` (`114 KB`, `arm64`): `sha256=ef5e25a6c07cf3f40f4eb1a2fee8d278439791bbcaffbca0d42de49f79519fce`
  - `kokoro-tts-macos` (`146 KB`, `arm64`, lazy `dlopen` of `AudioToolbox` only when `--play` is passed): `sha256=80d3e9cbb69e4f3fd147cf779c04426f833217e777c91c40ce50d8f9e670b513`
- **Offline Weights (stored outside git under `~/.local/share/omega-voice/{whisper,kokoro}/`):**
  - `whisper/model.safetensors` (`openai/whisper-tiny.en`, `151 MB`): `sha256=db59695928ded6043adaef491a53ef4e12da9611184d77c53baa691a60b958ad`
  - `whisper/vocab.json`: `sha256=3ba3c3109ff33976c4bd966589c11ee14fcaa1f4c9e5e154c2ed7f99d80709e7`
  - `kokoro/kokoro-v1_0.safetensors` (Apache-2.0 Kokoro-82M F32, `327 MB`): `sha256=4e9ecdf03b8b6cf906070390237feda473dc13327cb8d56a43deaa374c02acd8`
  - 8 Apache-2.0 voice packs (`af_heart` `sha256=4e40b08984cd84a86b4d07960939bd85bb6b3747dd747b7de48dca3aaeab37ca`, `af_bella`, `af_alloy`, `af_aoede`, `am_adam`, `am_michael`, `bf_emma`, `bm_george`).
- **Silent Checks, Negative Controls & Closed-Loop WER (`0.0%` WER):**
  - `OMEGA_VOICE_CHECK=1` PASS on both; `--list-voices` (8 voices) + `--dry-run` PASS; Whisper negative controls (`miss=2`, `badwav=3`, `corrupt=5`) and Kokoro negative controls (`noarg=2`, `badvoice=3`, `corrupt=5`) all PASS.
  - 3-sentence closed-loop proof (24 kHz WAV synthesis -> offline Whisper STT across `af_heart`, `am_michael`, `af_bella`): **`26/26` exact word match (`0.0%` WER)**.
  - Independent auditor novel closed-loop proof (`bf_emma`, `"Good morning. Mission control is green and fast."`): **`8/8` exact word match (`0.0%` WER)**.

## 3. Infrastructure Fix — Spark `:18090` `omega-router` `BOARD.md` Tail-Seek (`omega-harness` `b353738`)

Fixed false-busy GPU spawn wedge when `~/handoffs/BOARD.md` exceeded 64 KiB (`73,097 B`), independently audited PASS:

- **Landed:** Interplane `spark:git/omega-harness.git` `main` `b353738`, GitHub PR `drakestapleton/omega-harness#32` rebase-merged (`7ab0fc0`, `git diff main github/main` empty).
- **Changes (`om/router/omega_router.om`, `omega-inspector scan --strict` `rc=0 CLEAN`):** O(1) `fseek(SEEK_END)` 64 KiB tail read (`RT_BOARD_CAP=65536`) discarding mid-line split on files `> 65536 B`; trailing `.,:;` punctuation normalization; ignores explicit CPU-only/`| NOTE |`/prose mentions; 10-digit Unix-epoch + ISO-8601 expiry; 32 active claim slots; `--check-board` probe (`BOARD_IDLE` `rc=0` / `BOARD_BUSY` `rc=1`).
- **Verification:** Bit-exact cross-host static AArch64 ELF (`66,336 B`, `sha256=7405d1ec4b96da2b780f863945b2ad0a6f4cc16cf684eb38a32ce9c4afc69fe5`), Spark `sh om/tests/run.sh` `ALL_TESTS_PASS (63 checks)` including Section 16 (6 positive/negative `BOARD.md` controls), live `omega-router.service` active and serving `qwen4-35b-a3b-nvfp4` `:18090`.

## 4. Workstream #3a — Repair Droid v2 (`75.4%` Sealed `Repair-500`, Beats `70%` Bar)

Independently audited PASS (`train/src/engine_mutate.om` `sha256=adca5af2fdfd5c3a8f8a2a87fdf089449c4b770a7099220c200ea8bd9b26d5cc`, `train/src/run_repair.om` `sha256=d0f15a05ea3b96cb4c6e5963ad4af172a981c92e307f71d4b46800e60395621f`; bit-exact MacBook == Spark, `omega-inspector scan --strict` `rc=0 CLEAN`):

- **Zero-Leakage Corpus & Negative Controls:** Balanced 6-kind generator across all `1,543` `train_split.tsv` files (`8,548` train + `454` val + `1,643` Turn-2 `note err3 tok=` compiler-feedback pairs, tight error-centered windows `<= 250 B` / `<= 115` tok removing the `T=256` wall), `MIX_OK docs=10615 repo_held_skipped=82 bench_seen=0 tok_ok=1`, independent `bench seen`: `SEENSUM tasks 165 seen 0`, `0` overlap `repair_500_manifest.tsv` vs `train_split.tsv`, RLVR wins (`81/120`) strictly from `train_split.tsv`. Controls PASS: `SELFTEST_NOOP_PASS`, `SELFTEST_GUARD PASS`, `SELFTEST_HELDOUT_PASS`, `SELFTEST_TAMPER PASS expected_rc=61 got_rc=61`.
- **GB10 VFIO Training (`FULL_WORKLOAD_GPU_PASS`, `workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `model=ollm-15.8m-om2`, `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`):**
  - SFT (`8x50`, `lr=200`, `champ_r17` -> `repair_v2_nb_sft.ck`): `8/8` monotonic promotions (`val_u6: 1,356,245 -> 883,269`).
  - Turn-2 + RLVR Polish (`4x50`, `lr=100`, -> `repair_v2_promoted.ck`): `4/4` monotonic promotions (`val_u6: 827,786 -> 814,170`).
- **Sealed `Repair-500` Result (`N=500`, `k=8`, ZERO Tier-0, CPU-only, `~/work/omega-droids-train/repair_v2/eval/rep500_v2_t2m/res_*.txt`):**
  - **`pass@1` (greedy): `310/500` (`62.0%`)** (`+18.2 pp` over Wave 1 `43.8%`, `18.8x` over `champ_r17` `3.3%`).
  - **`pass@8` (`k=8`): `377/500` (`75.4%`)** (`+19.0 pp` over Wave 1 `56.4%`, **beats `70.0%` target by `+5.4 pp`**; solves `377/407 = 92.6%` of inspector-clean `orig.om` tasks).
  - 8-shard bit-exact sum (`tasks=500, pass1=310, pass8=377, kept=377`, `max_prm_bytes=249`): `s0 49/50`, `s1 30/39`, `s2 10/47`, `s3 36/43`, `s4 36/46`, `s5 47/49`, `s6 54/55`, `s7 48/48`.

## 5. Workstream #3b — Synth Droid v2 (`52.3%` Sealed `Synth-300`, Beats `50%` Bar), Live 3-Tier Cascade & Fleet Promotion

Owned Pure-OM-2 files (bit-exact MacBook == Spark SHA-256, `omega-inspector scan --strict` `rc=0 CLEAN`):
- `train/src/engine_backtrans.om` (`sha256=a99fd13663824872a5023b426b1c83234b23cd7fcfe9531bf63a0dd73b399f11`): 128 compositional families across Shapes `1..6`, note-aware dedup, OOD quota balancing, 8-stream `B=8` Qwen4 `:18090` back-translation (`SELFTEST_DISAGREE_PASS rejected=1 kept=0`).
- `train/src/mix.om` (`sha256=d3d5e88e32152c26e5cae3252aa0923b8935291c24dce6944cdd92df140741be`): exact-body + exact-note FNV-1a exclusion against `synth_300.om`, RLVR extra arg, 32,768-slot dedup (`SELFTEST_LEAK_PASS`, `SELFTEST_HELDOUT_PASS`, `SELFTEST_SYNTH_OVERLAP_PASS detected=1 dropped=1`).
- `train/src/run_synth.om` (`sha256=80fa8b444050bd4661b8d72ac186579b5de73312a01ffb6b8ba1cf977a5c5c8c`): `bench165` trailing-newline prompt fix + full GPU audit metadata (`SELFTEST_TAMPER PASS expected_rc=61 got_rc=61`).
- `train/src/cascade.om` (`sha256=9b6bceb8081e90514216a10a98031a3b3501e4cf45394bc2e09ddae9e2047c91`): Wave 2 `run_repair eval` Tier-1 wiring + few-shot OM-2 Qwen4 `:18090` Tier-2 prompts (`SELFTEST_QWEN_DOWN PASS fail_closed=1 qwen_down=1 solved=0`).

- **Zero-Leakage Corpora (`synth_v2/`):**
  - `SFT5` (`sft5_train.tok`, `2.5 MB`, `~1.25M` tok — `10x` Wave 1): `MIX_OK docs=16345 eng_bytes=2628270 repo_bytes=670448 repo_held_skipped=82 pruned_seen=0 synth_excl_dropped=119 dedup_dropped=242 bench_seen=0 tok_ok=1`; independent `bench seen`: `SEENSUM tasks 165 seen 0 functions 17368`; OOD counts: `bp=811 tl=344 sm=905 bs=535 sa=1269` + live `B=8` Qwen4 `:18090` round-trip pairs + `12,183` verified `SEENSUM=0` algorithmic functions + `20%` Arboris `repo-train.om`.
  - `RLVR1` (`rlvr1_train.tok`, `1.2 MB`): `MIX_OK docs=7883 eng_bytes=1263319 repo_bytes=334293 repo_held_skipped=82 pruned_seen=0 synth_excl_dropped=119 dedup_dropped=242 bench_seen=0 tok_ok=1`; `SEENSUM tasks 165 seen 0 functions 8500`.
- **GB10 VFIO Training (`FULL_WORKLOAD_GPU_PASS`, `workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `model=ollm-15.8m-om2`, `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`):**
  - `SFT5-A` (`8x50`, `lr=100`, `logs/sft5_400_rounds.tsv`): `8/8` monotonic promotions (`val_u6: 1,270,412 -> 346,705`).
  - `SFT5-B` (`4x50`, `lr=40->20`, `logs/sft5_600_rounds.tsv`): r3 `cb_rc=10` rollback + LR halve (`40->20`), r4 promoted (`342,105`).
  - `RLVR1` (`4x50`, `lr=25`, `logs/rlvr1_rounds.tsv`): `4/4` monotonic promotions (`val_u6: 331,631 -> 316,740`).
- **Sealed `Synth-300`, Frozen `bench165` & Live 3-Tier Cascade Scoreboard:**

| Evaluation | Model / Arm | Scope `N` | Wave 1 | **Wave 2** | Notes |
|---|---|---:|---:|---:|---|
| **Repair-500 Sealed** | `repair_v2_promoted.ck` | `500` | `43.8%` / `56.4%` | **`62.0%` (`310/500`) / `75.4%` (`377/500`)** | **BEATS 70% BAR (+5.4 pp)**; ZERO Tier-0 |
| **Synth-300 Sealed** | `synth_v2_promoted.ck` | `300` | `1.3%` / `3.3%` | **`38.7%` (`116/300`) / `52.3%` (`157/300`)** | **BEATS 50% BAR (+2.3 pp)**; `29.0x` `pass@1`, `15.7x` `pass@8`; `bytescan 45/60 (75.0%)`, `statemach 34/60 (56.7%)`, `satarith 30/60 (50.0%)`, `tbllookup 30/60 (50.0%)`, `bitpack 18/60 (30.0%)` |
| **Frozen `bench165`** | `synth_v2_promoted.ck` | `165` | `24/165` (`14.5%`) | **`22/165` (`13.3%`)** (`pass@8`: `NOT_RUN`) | Honest `-2` tasks vs Wave 1 while gaining `+147` on `Synth-300`; `compile=156/165`, `seen=0`, `passcut=0` |
| **Repair 3-Tier Cascade** | Tier-0 + `repair_v2` + Qwen4 `:18090` | `60` | `48.3%` (`46.7%` auto) | **`63.3%` (`38/60`) / `100.0%` solved (`63.3%` total auto)** | `tier0=9` (`10 ms`), `droid=29` (`2.6–3.9 s`), `qwen4=0` (`qwen_down=0`), `flywheel`: `in=0` |
| **Synth 3-Tier Cascade** | Tier-0 + `synth_v2` + Qwen4 `:18090` | `50` | `2.0%` (`2.0%` auto) | **`56.0%` (`28/50`) / `89.3%` solved (`50.0%` total auto)** | `tier0=0`, `droid=25` (`1.4–5.2 s`, `25x`), `qwen4=3` (`17.1–19.2 s`, `qwen_down=0`), `flywheel`: `in=3 verified=0 rejected=3` (fragments fail-closed) |

## 6. Promoted Wave 2 Checkpoints, `OLLMSP02` W4 Strands & Live Fleet Alignment

Wave 1 backups preserved on Spark disk (`repair_promoted.ck` `5d8d116f...`, `synth_promoted.ck` `e0c0933c...`). Zero binary checkpoints or strands committed to git.

- **Spark Disk Artifacts:**
  - `~/.local/share/omega-droids/strands/repair.sp2` (`19 KB`, `tamper_rc=61` PASS): `sha256=f92a3626e68bae3ca14a99f136d011245935b9be050dcad078d7b31f27412d4e`
  - `~/.local/share/omega-droids/strands/synth.sp2` (`19 KB`, `tamper_rc=61` PASS): `sha256=1814431509d6de974d6cd30beafeb137e6f773b6bf98c4ca593b5a00712cbfa2`
  - `~/work/omega-droids-train/ck/repair_v2_promoted.ck` (`363 MB`): `sha256=919021d671dd642cc9669a3e5427c4ff48e9954822b465f30e8bc33950d8f6da`
  - `~/work/omega-droids-train/ck/synth_v2_promoted.ck` (`363 MB`): `sha256=4139c5fb673b936a8ace1d0a041e1de0bb9e398dba66a3f11b1a3d38583798cb`
- **Live Services & `omega-fleet` Verification:**
  - Spark `:18098` symlink `~/.local/opt/ollm/omega-llm-15.8m-om2.ck` -> `synth_v2_promoted.ck` (`:18098/health` `status=ok`, `:18090/health` `status=ok gpu_phase=idle`).
  - `omega-fleet/backend/droid.om` (`sha256=87667008951f00645c62eb0ea7b4cd787591a7285c0885ed22f826801b74b944`) and `omega-fleet/backend/mrmoe_cascade.om` (`sha256=72d7f39981136cd20c6af3b6e199f1989115769ee2839d6d353013fb73f71903`): bit-exact MacBook == Spark, `omega-inspector scan --strict` CLEAN, `make spark-test` (`FLEET-GATE PASS`) & `make mac-test` (`FLEET-MAC CHECK PASS`), `omega-fleet.service` active, `:18500/api/v1/graph` serving both Wave 2 `repair.sp2` (`f92a3626...`) and `synth.sp2` (`18144315...`) with `tamper_rc: 61`.
- **Honest `NOT_RUN` Boundaries:**
  - `bench165` `pass@8` on `synth_v2_promoted.ck`: **`NOT_RUN`** (greedy `pass@1 = 22/165` measured).
