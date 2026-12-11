# Autonomous Droid Training, Sealed Suite, Cascade & Voice Receipt (`2026-12-11`)

- **Verdict:** **`FULL_WORKLOAD_GPU_PASS`** (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `gemm_shape=16384x384x384`, `model=ollm-15.8m-om2`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `PID_PRE=198589 == PID_POST=198589`)
- **Hardware & VFIO Boot:** NVIDIA DGX Spark GB10 (`000f:01:00.0`, PCI `10de:2e12`, GB20B / SM121, 48 SMs, ARM SMMUv3 `IOMMU group 20`, Linux `7.0.0-1019-nvidia`), one-shot `grub-reboot 'DGX OS GNU/Linux (Omega VFIO IORT Initrd M2)'` (`direct-relaxable`, zero UEFI/NVRAM/SPI touch), `omega-vfio-compute-32g-v6 36 --reflex` (`PID=198589`, `gb10-vfio-guard --check-only`: `HEALTHY magic=ok fault=0x00000000 pre_tv=0`).
- **Disclosed Firmware:** Uses NVIDIA read-only RSA-signed GSP microcode loaded strictly from pure-`.om` userspace over `vfio-pci` (`NVIDIA_MODS=0`).
- **Zero-Leakage & Hygiene:** All training/suite sources are 100% Pure Seeded Omega (`OM-2`), `omega-inspector scan --strict` `rc=0 CLEAN` (`0` hazards), zero binary checkpoints in git, zero copied AGPL benchmark files, `SEENSUM tasks 165 seen 0` verified across `synth_300.om`, `repair_train.om`, `repair_val.om`, `synth_train.om`, and `synth_val.om`.

## 1. Milestone 0 — Baseline Diagnosis (`train/src/diagnose.om`, `sha256=0d03aa599d61c99053ec602464bb9718bfee7ccf9fe1b9cd4cfbfe389c41c1a3`)

CPU-only evaluation on frozen `bench165` (`kvcache=1, slots=2, ctx=512`, `temp=0.0` greedy + `temp=0.7` distinct seeds; zero GPU `CLAIM`):

| Model Checkpoint | Scope `N` | `pass@1` Greedy | Compile | `pass@8` Emp (Unbiased) | `pass@32` Emp |
|---|---:|---:|---:|---:|---:|
| **15.8M `champ_r17_p21_h2315347.ck`** (`omega4096.bin`) | `165` (full) | **`23/165` (`13.9%`)** | `161/165` (`97.6%`, `0 noend`) | `28/165` (`17.0%` / `17.9%`) | `35/165` (`21.2%`) |
| 15.8M `omega-llm-15.8m-om2-rlvr3.ck` (`omega4096.bin`) | `165` (full, K=8) | `22/165` (`13.3%`) | `155/165` (`93.9%`, `0 noend`) | `28/165` (`17.0%` / `16.9%`) | `NOT_RUN` |
| 156M `branchA_rlvr_only_300.ck` (`merges4096.bin`) | `43` (stratified) | `5/43` (`11.6%`) | `42/43` (`97.7%`) | `5/43` (`11.6%`, +0 lift) | `NOT_RUN` |

- Exact greedy failure taxonomy (`champ_r17`, `N=165`): `pass=23`, `constant_only=0`, `off_by_const_arith=11`, `missing_branch=8`, `missing_loop=9`, `wrong_arg=16`, `syntax_noend_passcut=4` (`4/0/0`), `wrong_logic_other=94`.
- **Selected Base Checkpoint:** `champ_r17_p21_h2315347.ck` (highest pass@1, highest compile rate, `+52%` pass@32 diversity across all 10 families, ~10x faster on CPU `:18098` and GB10).

## 2. Milestones 1 & 2 — Sealed Held-Out Suites & Checked Data Engines (`train/src/{suites,engine_mutate,engine_backtrans,mix}.om`)

- **Disjoint SHA-256 File Split (`train/suites/SHA256SUMS.txt` 9/9 `OK`):** `train_split=1543`, `heldout_split=435` compiling `.om` files (`0` SHA overlap).
- **Repair-500 (sealed held-out):** `500/500` verified (`omc` PASS original, FAIL broken) across 6 break kinds (`missing_end=160`, `reserved_local=84`, `get_arity=84`, `off_by_one_bound=84`, `swapped_sub=84`, `global_arg=4`).
- **Synth-300 (sealed held-out):** `300/300` tasks across 5 new families (`bytescan=60`, `statemach=60`, `bitpack=60`, `satarith=60`, `tbllookup=60`), compiled + executed under `execpure`, verified non-constant, 100% pairwise distinct, `SEENSUM tasks 165 seen 0 functions 300`.
- **Training Corpora (`SEENSUM tasks 165 seen 0`):**
  - Repair: `repair_train.om` (`3,850` docs, `25.8%` Arboris rehearsal, `82` held-out repo docs skipped, `2` incidental AST collisions pruned) -> `repair_train.tok` (`1,916,060` bytes), `repair_val.tok` (`74,656` bytes, `204` docs).
  - Synth: `synth_train.om` (`1,701` docs, `27.5%` Arboris rehearsal, `8` live Qwen4 2-pass round-trip pairs + `1,674` program-first `omc` + `execpure` pairs, `0` overlap with `synth_300.om`) -> `synth_train.tok` (`251,500` bytes), `synth_val.tok` (`10,216` bytes, `94` docs).
- **Negative Controls (4/4 PASS, `rc=0`):** `engine_mutate --selftest-noop`, `engine_backtrans --selftest-disagree`, `mix --selftest-leak`, `mix --selftest-heldout`.

## 3. Milestones 3, 4 & 5b — GB10 VFIO Training, Promoted Strands, Sealed Gates & Live Cascade (`train/src/{run_repair,run_synth,engine_expert,cascade,flywheel}.om`)

- **GB10 VFIO BF16 Training (`25/25` rounds `FULL_WORKLOAD_GPU_PASS`, `workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `model=ollm-15.8m-om2`, `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `BOARD.md` `CLAIM`/`RELEASE` + `omdrv_lease_broker` + `rsi_circuit_breaker` `OMCB01`):**
  - **Repair SFT1 (promoted):** 6 x 50 BF16 steps (`lr=200`), `val_u6: 1,096,711 -> 862,983` (6/6 `cb_rc=0`). Repair SFT2 (10 x 50, `lr=500 -> 8`) triggered `OMCB01` rollback/LR-halving (`cb_rc=10`, best `877,540`), keeping SFT1.
  - **Synth SFT2 (promoted):** 1 x 25 BF16 steps (`lr=35`, ~2 epochs on 125K tokens), `val_u6=2,418,038`. Overfit Synth SFT1 (8 x 50, `lr=300`, 52 epochs -> `bench165` `2/165`) was cleanly rejected by the anti-regression gate.
- **Promoted Checkpoints & Cryptographic `OLLMSP02` W4 Strands (`19 KiB` each, 1-bit tamper `rc=61` verified; Spark disk only):**
  - `repair.sp2`: `sha256=66cad6c9a47b29056a27446e104c311315cc410bc0870c1e7d0e0837ea7846a3` (`tamper_rc=61`)
  - `synth.sp2`: `sha256=8c98c7e4fedb9d15bee9212315a413397b6eaeda0d6a0715254f1e5ee0d2b279` (`tamper_rc=61`)
  - `repair_promoted.ck`: `sha256=5d8d116fa83124431aff4029f4d4f02438bf3ae63a4ddcc835b668d38e110d27`
  - `synth_promoted.ck`: `sha256=e0c0933c2ff403d10a153c6ff749c2eb5ef9375e7997ebf4d41e50df3f758ab1`
- **All 6 Training/Cascade/Flywheel Self-Tests PASS (`rc=0`):** `engine_expert --selftest-oracle`, `flywheel --selftest-oracle`, `run_repair --selftest-guard`, `run_repair --selftest-tamper` (`rc=61`), `run_synth --selftest-tamper` (`rc=61`), `cascade --selftest-qwen-down` (`fail_closed=1`).

### Honest Sealed Gate & Live 3-Tier Cascade Results

| Evaluation | Model / Cascade | Scope `N` | `pass@1` / Solve Rate | `pass@8` / Autonomous Share | Notes |
|---|---|---:|---:|---:|---|
| Repair-500 Baseline | `champ_r17` (15.8M) | `30` (stratified) | `1/30` (`3.3%`) | `2/30` (`6.7%`) | Baseline before Repair SFT |
| **Repair-500 Sealed Full** | `repair_promoted.ck` | **`500`** | **`219/500` (`43.8%`)** | **`282/500` (`56.4%`)** | **13.3x `pass@1` / 8.4x `pass@8` lift**; shard 7 `43/49` (`87.8%`); `T=256` truncates `>140`-tok windows |
| **Frozen `bench165`** | `synth_promoted.ck` | **`165`** | **`24/165` (`14.5%`)** | `NOT_RUN` (`pass@all K=1+greedy = 25/165`) | **Beats `champ_r17` (`23/165`)**, `compile=159/165`, `0 noend`, `0 passcut` |
| **Synth-300 Sealed Full** | `synth_promoted.ck` | **`300`** | `4/300` (`1.3%`) | `10/300` (`3.3%`) | `10/32` (`31.3%`) in `bytescan`; `0/268` across OOD families |
| **Repair 3-Tier Cascade** | Tier-0 + `repair_promoted` + Qwen4 `:18090` | `60` (stratified, 6 kinds) | **`29/60` (`48.3%`)** | **`28/29` (`96.6%` of solved) / `46.7%` total** | `tier0=9` (`13 ms` avg), `droid=19`, `qwen4=1` (`19,154 ms`, `qwen_down=0`); `flywheel`: `in=1 verified=0 rejected=1` (window fragment fail-closed) |
| **Synth 3-Tier Cascade** | Tier-0 + `synth_promoted` + Qwen4 `:18090` | `50` (stratified, 5 families) | `1/50` (`2.0%`) | `1/1` (`100%` of solved) / `2.0%` total | `droid=1` (`8,342 ms`), `qwen4=0` (`qwen_down=0`); `flywheel`: `in=0 verified=0 rejected=0` |

## 4. Milestone 5a — Fleet Alignment, GPU Voice Latency & Pure-OM macOS Voice

- **Spark GPU Sharing & Voice Latency (`FULL_WORKLOAD_GPU_PASS`, `workload_kind=decode`, `payload_bytes=22548578304`, `layers=40`, `tokens=164`, `model=qwen4-35b-a3b-nvfp4`, `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`):**
  - Cold-load (`qwen4-35b-a3b-nvfp4`, `enable_thinking=false`, `stream=true`): backend spawn-to-ready `11.03 s`, first token TTFT **`12,611 ms`**, total `13,100 ms` (`HTTP 200`).
  - Warm `--no-think` voice turns (`max_tokens=48`): **B=1 mean TTFT `1,108 ms`** (`1,081 / 1,146 / 1,097 ms`); **B=4 concurrent mean TTFT `3,543 ms`** (`7,259 ms` aggregate wall, 4/4 `HTTP 200`).
- **Live Serving & Fleet Alignment:** `omega-fleet` commit `782e974` aligned `llm_client.om` to `qwen4-35b-a3b-nvfp4` and registered `repair.sp2` + `synth.sp2` (`strands_sp2=13`, `repair_sp2_ready=1`, `synth_sp2_ready=1`, `cert_18098_up=1`). Loopback `:18098` hot-swapped to `synth_promoted.ck` (`cpu_pid=807961`, `omega-router` `gpu_phase=idle`).
- **Pure-OM On-Device macOS Voice (`cockpit/voice/{tts_macos.om,stt_ondevice_macos.om}`):** Both `omega-inspector scan --strict` `rc=0 CLEAN`, ad-hoc signed, `otool -L`: `libSystem.B.dylib` only, zero cloud telemetry. Silent `OMEGA_VOICE_CHECK=1` PASS on both (`tts-macos` voice ranking `Premium > Enhanced > Default`, `--list-voices`/`--voice`/`--dry-run`, negative controls `rc=2`/`rc=6`; `stt-macos` `requiresOnDeviceRecognition=1` verified).
- **Honest `NOT_RUN` Boundaries:**
  - Live macOS interactive Speech-to-Text transcription: **`NOT_RUN`** (headless CLI lacks interactive macOS Speech TCC grant; `stt-macos` cleanly fails closed with `authorizationStatus=0`, `rc=4`).
  - `bench165` `pass@8` on `synth_promoted.ck`: **`NOT_RUN`** (greedy `pass@1 = 24/165` and `pass@all K=1+greedy = 25/165` measured).
