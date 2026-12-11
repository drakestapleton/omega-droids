# Omega Droids Training Factory (`train/`)

100% Pure Seeded Omega (`OM-2`) autonomous droid training factory, RLVR expert iteration engine, 3-tier sovereign cascade scoreboard, and escalation flywheel. Zero Python, zero C, zero binary checkpoints in git, zero copied AGPL benchmark files.

## Pure-OM-2 Binaries (`train/build.sh`)

Compile all 5 training, RLVR, cascade, and flywheel binaries with `sh train/build.sh` (13 lines, compile-only, atomic `mv -f`, `~/omega-mv/seed/out/omc`):

- [`src/run_repair.om`](src/run_repair.om) — Repair droid SFT + GB10 VFIO guarded trainer (`BOARD.md` `CLAIM`/`RELEASE`, `gb10-vfio-guard`, `omdrv_lease_broker` P2 holder `311`, `rsi_circuit_breaker` `OMCB01`, `PID_PRE==PID_POST`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `model=ollm-15.8m-om2`, `scope=FULL_WORKLOAD_GPU_PASS`, HALT on first GPU error) + `OLLMSP02` W4 crystallization (`repair.sp2`, 1-bit tamper `rc=61`).
- [`src/run_synth.om`](src/run_synth.om) — Synth droid SFT + GB10 VFIO guarded trainer (holder `312`) + `OLLMSP02` W4 crystallization (`synth.sp2`, 1-bit tamper `rc=61`) + frozen `bench165` evaluator (invokes Spark `bench` in place; zero AGPL files copied).
- [`src/engine_expert.om`](src/engine_expert.om) — RLVR expert iteration & sealed suite evaluator (`k=8` best-of-N over loopback HTTP `/v1/completions`, verified by `omc`, `omega-inspector scan --strict`, and native pure-OM Synth-300 Shapes `1/2/3/4/6` harness under Landlock+seccomp-BPF `execpure`; emits NUL-delimited `end\n\x00` RLVR corpora).
- [`src/cascade.om`](src/cascade.om) — 3-tier sovereign cascade scoreboard (Tier-0 deterministic localizer -> Tier-1 promoted Droid best-of-8 + 1 compiler-error repair turn -> Tier-2 Qwen4-35B-A3B `:18090` escalation with `enable_thinking:false` and markdown fence stripping) measuring honest `droid_share`, `solve_rate`, and per-tier latency.
- [`src/flywheel.om`](src/flywheel.om) — Independently re-verifies Tier-2 Qwen4 escalations via `omc` + `omega-inspector scan --strict` and harvests clean `end\n\x00` teacher pairs (fail-closed on any fragment or hazard).

## Static Verification & Live Negative Controls (Spark AArch64)

All 5 `.om` sources compile cleanly with `~/omega-mv/seed/out/omc`, pass `omega-inspector scan --strict` (`rc=0`, `verdict: "CLEAN"`, `0` hazards), and pass all 6 live Spark positive + negative controls:

| Binary | Self-Test / Negative Control | Verified Output | Exit |
|---|---|---|---|
| `engine_expert` | `--selftest-oracle` | `SELFTEST_ORACLE PASS pos=1 neg_syntax=0 neg_wrong=0 neg_hazard=0` | `0` |
| `flywheel` | `--selftest-oracle` | `SELFTEST_ORACLE PASS verified=1 rejected=2` | `0` |
| `run_repair` | `--selftest-guard` | `SELFTEST_GUARD PASS claim_blocks=1 release_allows=1` | `0` |
| `run_repair` | `--selftest-tamper` | `SELFTEST_TAMPER PASS expected_rc=61 got_rc=61` | `0` |
| `run_synth` | `--selftest-tamper` | `SELFTEST_TAMPER PASS expected_rc=61 got_rc=61` | `0` |
| `cascade` | `--selftest-qwen-down` | `SELFTEST_QWEN_DOWN PASS fail_closed=1 qwen_down=1 solved=0` | `0` |

## Spark GB10 VFIO Training Receipts (2026-12-11)

- **Base checkpoint (locked by Milestone 0 diagnosis)**: `/home/drakestapleton/work/ollm-apu-phase2-20261124/ckpt/champ_r17_p21_h2315347.ck` (`15.8M`, `OLLMCK03`, `V=4096, T=256, D=384, L=8`, merges `omega4096.bin`).
- **Hardware & Safety Gate**: Clean `DGX OS GNU/Linux (Omega VFIO IORT Initrd M2)` boot (`direct-relaxable`, zero UEFI/NVRAM/SPI touch), `omega-vfio-compute-32g-v6 36 --reflex` (`PID=198589`), `25/25` BF16 GPU rounds `scope=FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `gemm_shape=16384x384x384`, `model=ollm-15.8m-om2`), `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `BOARD.md` `CLAIM`/`RELEASE` balanced.

| Run | Steps x Stride | LR (`lr_micro`) | Val Loss (`val_u6`) | `OMCB01` Outcome | GPU Scope (`workload_kind=training`, `layers=8`, `tokens=16384`, `payload_bytes=380633088`, `XID_DELTA=0`) |
|---|---|---|---|---|---|
| **Repair SFT1 (promoted)** | 6 x 50 (`300`) | `200` | `1,096,711 -> 862,983` | 6/6 promoted (`cb_rc=0`) | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| Repair SFT2 (guarded) | 10 x 50 (`500`) | `500 -> 8` | `877,540` (best r1) | 9/10 `cb_rc=10` rollback + LR halve; kept SFT1 | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| Synth SFT1 (rejected) | 8 x 50 (`400`, 52 epochs) | `300 -> 18` | `387,887 -> 313,964` | Overfit `125K` tok (`bench165` `23 -> 2/165`); rejected | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Synth SFT2 (promoted)** | 1 x 25 (`25`, ~2 epochs) | `35` | `2,418,038` | Promoted; beats `champ_r17` on `bench165` (`24/165`) | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |

## Promoted Checkpoints & Cryptographic `OLLMSP02` W4 Strands (Spark Disk Only)

| Artifact (Spark Path) | Size | Tamper Gate | SHA-256 |
|---|---|---|---|
| `~/.local/share/omega-droids/strands/repair.sp2` | `19 KB` | `rc=61` PASS | `66cad6c9a47b29056a27446e104c311315cc410bc0870c1e7d0e0837ea7846a3` |
| `~/.local/share/omega-droids/strands/synth.sp2` | `19 KB` | `rc=61` PASS | `8c98c7e4fedb9d15bee9212315a413397b6eaeda0d6a0715254f1e5ee0d2b279` |
| `~/work/omega-droids-train/ck/repair_promoted.ck` | `363 MB` | — | `5d8d116fa83124431aff4029f4d4f02438bf3ae63a4ddcc835b668d38e110d27` |
| `~/work/omega-droids-train/ck/synth_promoted.ck` | `363 MB` | — | `e0c0933c2ff403d10a153c6ff749c2eb5ef9375e7997ebf4d41e50df3f758ab1` |

## Honest Measured Sealed Gate & Live Cascade Scoreboard

All candidates verified by `omc` + `omega-inspector scan --strict` (+ `execpure` test-vector execution for Synth/bench165). Receipts live on Spark under `~/work/omega-droids-train/runs/{b165_syn_sft2,final_gates_v2}/`.

| Benchmark / Suite | Model / Arm | Scope `N` | `pass@1` (greedy) | `pass@8` (`t=0.7`) | Notes |
|---|---|---|---|---|---|
| **Repair-500** (baseline) | `champ_r17` (15.8M) | `30` (stratified) | `1/30` (`3.3%`) | `2/30` (`6.7%`) | Untrained on `note omc error` window format |
| **Repair-500** (sealed full) | `repair_promoted.ck` | **`500` (full)** | **`219/500` (`43.8%`)** | **`282/500` (`56.4%`)** | **+40.5 pp `pass@1` (13.3x), +49.7 pp `pass@8` (8.4x)**; shard 7 hit `43/49` (`87.8%`); long `>140`-tok windows hit `T=256` cap |
| **Frozen `bench165`** | `champ_r17` (baseline) | `165` (full) | `23/165` (`13.9%`) | `28/165` (`17.0%`) | Milestone 0 baseline (`compile=161/165`) |
| **Frozen `bench165`** | `synth_promoted.ck` | **`165` (full)** | **`24/165` (`14.5%`)** | `NOT_RUN` (`pass@all K=1+greedy = 25/165`) | **Beats `champ_r17` (+1 task)**, `compile=159/165`, `0 noend`, `0 passcut` |
| **Synth-300** (sealed full) | `synth_promoted.ck` | **`300` (full)** | `4/300` (`1.3%`) | `10/300` (`3.3%`) | `10/32` (`31.3%`) in `bytescan` chunk 0; `0/268` across OOD `statemach`/`bitpack`/`satarith`/`tbllookup` families |

### Live 3-Tier Cascade (`cascade.om`) + Flywheel (`flywheel.om`)

| Suite | Scope `N` | Tier-0 (0 tok) | Tier-1 Droid | Tier-2 Qwen4 (`:18090`) | Unsolved | Solve Rate | Autonomous Share (`T0+D`) | Flywheel (`flywheel.om`) |
|---|---|---|---|---|---|---|---|---|
| **Repair-500 Cascade** | `60` (stratified, all 6 kinds) | **`9`** (`13 ms` avg) | **`19`** (`4.2–32.4 s`) | `1` (`19,154 ms`, `qwen_down=0`) | `31` | **`29/60` (`48.3%`)** | **`28/29` (`96.6%` of solved) / `46.7%` of total** | `in=1 verified=0 rejected=1` (window fragment rejected fail-closed) |
| **Synth-300 Cascade** | `50` (stratified, all 5 families) | `0` | **`1`** (`8,342 ms`) | `0` (`qwen_down=0`) | `49` | `1/50` (`2.0%`) | `1/1` (`100%` of solved) / `2.0%` of total | `in=0 verified=0 rejected=0` |

### Honest Gap Analysis (Next Iteration Engineering Targets)
1. **Repair-500 (`56.4%` vs `70%` bar)**: The 15.8M model's `T=256` context window truncates prompts exceeding `~140` tokens (`r250` = 223 prompt tokens -> only 33 output tokens before window slide). Moving Repair to a `T=512`+ checkpoint or emitting line-diff patches (`L<n>: <replacement>`) instead of repeating the full `+/-12`-line window removes the `T=256` wall cleanly.
2. **Synth-300 (`3.3%` vs `50%` bar) & `bench165` (`24/165` vs `42/165` bar)**: 15.8M solved `10/32` (`31.3%`) of `bytescan` and beat `champ_r17` on `bench165`, but needs a `10x` larger verified multi-family program-first Synth RLVR corpus (beyond `125K` tokens) plus few-shot OM-2 syntax examples in Qwen4's Tier-2 system prompt so Qwen4 escalations clear `omc` + `execpure` and feed `flywheel.om`.
