# Omega Droids Training Factory (`train/`)

100% Pure Seeded Omega (`OM-2`) autonomous droid training factory, scaled `B=8` back-translation + compositional synthesizer, RLVR expert iteration engine, 3-tier sovereign cascade scoreboard, and escalation flywheel. Zero Python, zero C, zero binary checkpoints in git, zero copied AGPL benchmark files.

## Pure-OM-2 Sources (`train/src/` & `train/build.sh`)

All training, data synthesis, mixing, RLVR, cascade, and flywheel tools are pure seeded `OM-2` compiled with `~/omega-mv/seed/out/omc` (`train/build.sh` compiles the 5 core runner binaries; `engine_mutate`, `engine_backtrans`, and `mix` compile directly with `omc`):

- [`src/engine_mutate.om`](src/engine_mutate.om) — Balanced 6-kind repair mutator across 1,543 `train_split.tsv` files (`8,548` train + `454` val + `1,643` Turn-2 `note err3 tok=` compiler-feedback pairs), tight error-centered windows (`<= 250 B` / `<= 115` tok, zero `T=256` truncation), `note bad -> note fix` inline target + `I <k>` insert for `missing_end`, `--selftest-noop`.
- [`src/engine_backtrans.om`](src/engine_backtrans.om) — Wave 2 128-family compositional program synthesizer across all 6 signatures (`Shapes 1..6`, including Shape 5 `a edit ulong 8 n ulong to void`), note-aware deduplication, OOD family quota balancing (`bytescan`, `statemach`, `bitpack`, `satarith`, `tbllookup`), and 8-stream concurrent `B=8` Qwen4 (`:18090`, `qwen4-35b-a3b-nvfp4`, `enable_thinking:false`) program-first back-translation with independent round-trip verification (`--selftest-disagree`).
- [`src/mix.om`](src/mix.om) — Corpus mixer with Arboris `repo-train.om` rehearsal, `heldout_paths.tsv` exclusion, `bench seen` leak pruning, optional 13th-arg exact-body + exact-note FNV-1a exclusion against sealed `synth_300.om`, optional 14th-arg RLVR extra corpus, and 32,768-slot document deduplication (`--selftest-leak`, `--selftest-heldout`, `--selftest-synth-overlap`).
- [`src/run_repair.om`](src/run_repair.om) — Repair droid SFT + Turn-2/RLVR GB10 VFIO guarded trainer (`BOARD.md` `CLAIM`/`RELEASE`, `gb10-vfio-guard`, `omdrv_lease_broker` P2 holder `311`, `rsi_circuit_breaker` `OMCB01`, `PID_PRE==PID_POST`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `model=ollm-15.8m-om2`, `scope=FULL_WORKLOAD_GPU_PASS`, HALT on first GPU error), blind `eval` mode (error-centered localization + Turn-2 `OMC_DIAGNOSTICS=2` refocusing + full-file `omc` + `omega-inspector scan --strict`), and `OLLMSP02` W4 crystallization (`repair.sp2`, 1-bit tamper `rc=61`).
- [`src/run_synth.om`](src/run_synth.om) — Synth droid SFT + RLVR GB10 VFIO guarded trainer (holder `312`, `scope=FULL_WORKLOAD_GPU_PASS`) + `OLLMSP02` W4 crystallization (`synth.sp2`, 1-bit tamper `rc=61`) + frozen `bench165` evaluator (invokes Spark `bench` in place; zero AGPL files copied; preserves trailing prompt newline cleanly without double-newline drift).
- [`src/engine_expert.om`](src/engine_expert.om) — RLVR expert iteration & sealed suite evaluator (`k=8` best-of-N over loopback HTTP `/v1/completions`, verified by `omc`, `omega-inspector scan --strict`, and native pure-OM Synth-300 Shapes `1..6` harness under Landlock+seccomp-BPF `execpure`; emits NUL-delimited `end\n\x00` RLVR corpora).
- [`src/cascade.om`](src/cascade.om) — 3-tier sovereign cascade scoreboard (Tier-0 deterministic localizer -> Tier-1 promoted Repair v2 `run_repair eval` / Synth v2 `engine_expert` best-of-8 -> Tier-2 Qwen4-35B-A3B `:18090` with dedicated few-shot OM-2 system prompts, `enable_thinking:false`, and markdown fence stripping) measuring honest `droid_share`, `solve_rate`, and per-tier latency.
- [`src/flywheel.om`](src/flywheel.om) — Independently re-verifies Tier-2 Qwen4 escalations via `omc` + `omega-inspector scan --strict` and harvests clean `end\n\x00` teacher pairs (fail-closed on any fragment or hazard).

## Static Verification & Live Negative Controls (Spark AArch64)

All 8 `.om` sources compile cleanly with `~/omega-mv/seed/out/omc`, pass `omega-inspector scan --strict` (`rc=0`, `verdict: "CLEAN"`, `0` hazards), and pass all 10 live Spark positive + negative controls:

| Binary | Self-Test / Negative Control | Verified Output | Exit |
|---|---|---|---|
| `engine_mutate` | `--selftest-noop` | `SELFTEST_NOOP_PASS` | `0` |
| `engine_backtrans` | `--selftest-disagree` | `SELFTEST_DISAGREE_PASS rejected=1 kept=0` | `0` |
| `mix` | `--selftest-leak` | `SELFTEST_LEAK_PASS` | `0` |
| `mix` | `--selftest-heldout` | `SELFTEST_HELDOUT_PASS` | `0` |
| `mix` | `--selftest-synth-overlap` | `SELFTEST_SYNTH_OVERLAP_PASS detected=1 dropped=1` | `0` |
| `engine_expert` | `--selftest-oracle` | `SELFTEST_ORACLE PASS pos=1 neg_syntax=0 neg_wrong=0 neg_hazard=0` | `0` |
| `flywheel` | `--selftest-oracle` | `SELFTEST_ORACLE PASS verified=1 rejected=2` | `0` |
| `run_repair` | `--selftest-guard` | `SELFTEST_GUARD PASS claim_blocks=1 release_allows=1` | `0` |
| `run_repair` | `--selftest-tamper` | `SELFTEST_TAMPER PASS expected_rc=61 got_rc=61` | `0` |
| `run_synth` | `--selftest-tamper` | `SELFTEST_TAMPER PASS expected_rc=61 got_rc=61` | `0` |
| `cascade` | `--selftest-qwen-down` | `SELFTEST_QWEN_DOWN PASS fail_closed=1 qwen_down=1 solved=0` | `0` |

## Spark GB10 VFIO Training Receipts (2026-12-11 — Wave 1 & Wave 2)

- **Base checkpoint (locked by Milestone 0 diagnosis)**: `/home/drakestapleton/work/ollm-apu-phase2-20261124/ckpt/champ_r17_p21_h2315347.ck` (`15.8M`, `OLLMCK03`, `V=4096, T=256, D=384, L=8`, merges `omega4096.bin`).
- **Hardware & Safety Gate**: Clean `DGX OS GNU/Linux (Omega VFIO IORT Initrd M2)` boot (`direct-relaxable`, zero UEFI/NVRAM/SPI touch), `omega-vfio-compute-32g-v6 36 --reflex` (`PID=198589`), every GPU round verified `scope=FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `gemm_shape=16384x384x384`, `model=ollm-15.8m-om2`), `PID_PRE=198589 == PID_POST=198589`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `BOARD.md` `CLAIM`/`RELEASE` balanced.
- **Wave 2 Zero-Leakage Corpus Gates**:
  - **Repair v2 (`repair_v2_t2m_train.om` / `val.om`)**: `MIX_OK docs=10615 repo_held_skipped=82 bench_seen=0 tok_ok=1`; independent `bench seen`: `SEENSUM tasks 165 seen 0`; `0` overlap `repair_500_manifest.tsv` vs `train_split.tsv`; RLVR wins (`81/120`) harvested strictly from `train_split.tsv`.
  - **Synth v2 SFT5 (`sft5_train.tok`, `2.5 MB`, `~1.25M` tok — `10x` Wave 1)**: `MIX_OK docs=16345 eng_bytes=2628270 repo_bytes=670448 repo_held_skipped=82 pruned_seen=0 synth_excl_dropped=119 dedup_dropped=242 bench_seen=0 tok_ok=1`; independent `bench seen`: `SEENSUM tasks 165 seen 0 functions 17368`; OOD counts: `bp=811 tl=344 sm=905 bs=535 sa=1269` + `B=8` Qwen4 `:18090` round-trip pairs + `12,183` verified `SEENSUM=0` algorithmic functions + `20%` Arboris `repo-train.om`.
  - **Synth v2 RLVR1 (`rlvr1_train.tok`, `1.2 MB`)**: `MIX_OK docs=7883 eng_bytes=1263319 repo_bytes=334293 repo_held_skipped=82 pruned_seen=0 synth_excl_dropped=119 dedup_dropped=242 bench_seen=0 tok_ok=1`; independent `bench seen`: `SEENSUM tasks 165 seen 0 functions 8500`.

| Run | Steps x Stride | LR (`lr_micro`) | Val Loss (`val_u6`) | `OMCB01` Outcome | GPU Scope (`workload_kind=training`, `layers=8`, `tokens=16384`, `payload_bytes=380633088`, `XID_DELTA=0`) |
|---|---|---|---|---|---|
| Wave 1 Repair SFT1 (archived) | 6 x 50 (`300`) | `200` | `1,096,711 -> 862,983` | 6/6 promoted (`cb_rc=0`); superseded by Wave 2 | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| Wave 1 Synth SFT2 (archived) | 1 x 25 (`25`) | `35` | `2,418,038` | `bench165` `24/165`, `Synth-300` `3.3%`; superseded by Wave 2 | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Wave 2 Repair v2 SFT** | 8 x 50 (`400`) | `200` | `1,356,245 -> 883,269` | 8/8 monotonic promotions (`cb_rc=0`) | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Wave 2 Repair v2 Turn-2 + RLVR (promoted)** | 4 x 50 (`200`) | `100` | `827,786 -> 814,170` | 4/4 monotonic promotions (`cb_rc=0`); **`Repair-500` `75.4%`** | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Wave 2 Synth v2 SFT5-A** | 8 x 50 (`400`) | `100` | `1,270,412 -> 346,705` | 8/8 monotonic promotions (`cb_rc=0`) | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Wave 2 Synth v2 SFT5-B** | 4 x 50 (`200`) | `40 -> 20` | `345,520 -> 342,105` | r3 `cb_rc=10` rollback + LR halve; r4 promoted (`cb_rc=0`) | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |
| **Wave 2 Synth v2 RLVR1 (promoted)** | 4 x 50 (`200`) | `25` | `331,631 -> 316,740` | 4/4 monotonic promotions (`cb_rc=0`); **`Synth-300` `52.3%`** | `FULL_WORKLOAD_GPU_PASS` (`workload_kind=training`, `payload_bytes=380633088`, `layers=8`, `tokens=16384`, `XID_DELTA=0`) |

## Promoted Wave 2 Checkpoints & Cryptographic `OLLMSP02` W4 Strands (Spark Disk Only)

Wave 1 checkpoints (`repair_promoted.ck` `5d8d116f...`, `synth_promoted.ck` `e0c0933c...`) are preserved on Spark disk as rollback backups. Active `:18098` symlink (`~/.local/opt/ollm/omega-llm-15.8m-om2.ck`) points to `synth_v2_promoted.ck`; `omega-fleet` (`:18500/api/v1/graph`) serves both Wave 2 `OLLMSP02` digests.

| Artifact (Spark Path) | Size | Tamper Gate | SHA-256 |
|---|---|---|---|
| `~/.local/share/omega-droids/strands/repair.sp2` | `19 KB` | `rc=61` PASS | `f92a3626e68bae3ca14a99f136d011245935b9be050dcad078d7b31f27412d4e` |
| `~/.local/share/omega-droids/strands/synth.sp2` | `19 KB` | `rc=61` PASS | `1814431509d6de974d6cd30beafeb137e6f773b6bf98c4ca593b5a00712cbfa2` |
| `~/work/omega-droids-train/ck/repair_v2_promoted.ck` | `363 MB` | — | `919021d671dd642cc9669a3e5427c4ff48e9954822b465f30e8bc33950d8f6da` |
| `~/work/omega-droids-train/ck/synth_v2_promoted.ck` | `363 MB` | — | `4139c5fb673b936a8ace1d0a041e1de0bb9e398dba66a3f11b1a3d38583798cb` |

## Honest Measured Sealed Gate & Live Cascade Scoreboard

Sealed suite hashes verified `9/9 OK` (`~/work/omega-droids-train/suites/SHA256SUMS.txt`). All candidates verified by `omc` + `omega-inspector scan --strict` (+ `execpure` test-vector execution for Synth/bench165). Wave 2 receipts live on Spark under `~/work/omega-droids-train/repair_v2/eval/rep500_v2_t2m/` and `~/work/omega-droids-train/synth_v2/runs/{final_rlvr1,wave2_cascade,wave2_cascade_rep60}/`.

| Benchmark / Suite | Model / Arm | Scope `N` | `pass@1` (greedy) | `pass@8` (`k=8`) | Notes |
|---|---|---|---|---|---|
| **Repair-500** (baseline) | `champ_r17` (15.8M) | `30` (stratified) | `1/30` (`3.3%`) | `2/30` (`6.7%`) | Untrained on `note omc error` window format |
| **Repair-500** (Wave 1) | `repair_promoted.ck` | `500` (full) | `219/500` (`43.8%`) | `282/500` (`56.4%`) | Wave 1 baseline; long `>140`-tok windows hit `T=256` cap |
| **Repair-500** (Wave 2 sealed full) | `repair_v2_promoted.ck` | **`500` (full)** | **`310/500` (`62.0%`)** | **`377/500` (`75.4%`)** | **BEATS 70% BAR (+5.4 pp)**; `+19.0 pp` over Wave 1; ZERO Tier-0; `377/407` (`92.6%`) of inspector-clean `orig.om` tasks |
| **Synth-300** (Wave 1) | `synth_promoted.ck` | `300` (full) | `4/300` (`1.3%`) | `10/300` (`3.3%`) | `10/32` (`31.3%`) in `bytescan` chunk 0; `0/268` across OOD families |
| **Synth-300** (Wave 2 sealed full) | `synth_v2_promoted.ck` | **`300` (full)** | **`116/300` (`38.7%`)** | **`157/300` (`52.3%`)** | **BEATS 50% BAR (+2.3 pp)**; **`29.0x` `pass@1`, `15.7x` `pass@8`** over Wave 1; **4/5 OOD families `>= 50%`**: `bytescan 45/60 (75.0%)`, `statemach 34/60 (56.7%)`, `satarith 30/60 (50.0%)`, `tbllookup 30/60 (50.0%)`, `bitpack 18/60 (30.0%)` |
| **Frozen `bench165`** (baseline) | `champ_r17` (15.8M) | `165` (full) | `23/165` (`13.9%`) | `28/165` (`17.0%`) | Milestone 0 baseline (`compile=161/165`) |
| **Frozen `bench165`** (Wave 1) | `synth_promoted.ck` | `165` (full) | `24/165` (`14.5%`) | `NOT_RUN` | `compile=159/165`, `0 noend`, `0 passcut` |
| **Frozen `bench165`** (Wave 2) | `synth_v2_promoted.ck` | **`165` (full)** | **`22/165` (`13.3%`)** | `NOT_RUN` | Honest `-2` tasks vs Wave 1 while gaining `+147` tasks on `Synth-300`; `compile=156/165`, `seen=0`, `passcut=0` (`arith 9/20`, `rewrite 4/32`, `digits 3/11`, `scan 2/7`, `branch/loop/fold/count 1` each, `bits/select 0`) |

### Live 3-Tier Cascade (`cascade.om`) + Flywheel (`flywheel.om`)

| Suite & Wave | Scope `N` | Tier-0 (0 tok) | Tier-1 Droid | Tier-2 Qwen4 (`:18090`) | Unsolved | Solve Rate | Autonomous Share (`T0+D`) | Flywheel (`flywheel.om`) |
|---|---|---|---|---|---|---|---|---|
| Repair-500 Cascade (Wave 1) | `60` | `9` (`13 ms` avg) | `19` (`4.2–32.4 s`) | `1` (`19.2 s`, `qwen_down=0`) | `31` | `29/60` (`48.3%`) | `28/29` (`96.6%` of solved) / `46.7%` of total | `in=1 verified=0 rejected=1` |
| **Repair-500 Cascade (Wave 2)** | **`60`** | **`9`** (`10 ms` avg) | **`29`** (`2.6–3.9 s`) | `0` (`qwen_down=0`) | `22` | **`38/60` (`63.3%`)** | **`38/38` (`100.0%` of solved) / `63.3%` of total** (`+16.6 pp`) | `in=0 verified=0 rejected=0` |
| Synth-300 Cascade (Wave 1) | `50` | `0` | `1` (`8.3 s`) | `0` (`qwen_down=0`) | `49` | `1/50` (`2.0%`) | `1/1` (`100%` of solved) / `2.0%` of total | `in=0 verified=0 rejected=0` |
| **Synth-300 Cascade (Wave 2)** | **`50`** | `0` | **`25`** (`1.4–5.2 s`, `25x`) | **`3`** (`17.1–19.2 s`, `qwen_down=0`) | `22` | **`28/50` (`56.0%`, `28x`)** | **`25/28` (`89.3%` of solved) / `50.0%` of total** (`+48.0 pp`) | `in=3 verified=0 rejected=3` (fragments rejected fail-closed) |

### Honest Remaining Gaps (Wave 3 Engineering Targets)
1. **Frozen `bench165` (`22/165` vs `42/165` stretch target)**: Wave 2 prioritized lifting sealed `Synth-300` from `3.3%` to `52.3%` (`+147` tasks) at a `-2` task trade-off on `bench165` (`pass@1` `22/165`, `bits 0/15`, `branch 1/39`, `loop 1/16`, `select 0/4`). Lifting `bench165` past `42/165` requires scaling multi-step algorithmic RLVR (`branch`/`loop`/`bits`/`select`/`fold`) and/or moving from `15.8M` (`T=256`) to a `35M–60M` (`T=512`) OM-2 checkpoint.
2. **Tier-2 Flywheel Harvest (`verified=0` on fragments)**: `cascade.om` solved `3` additional `Synth-300` tasks via Qwen4 `:18090` with the new few-shot OM-2 prompt, and `flywheel.om` correctly fail-closed on raw function fragments that omit the outer `om2` module header. Emitting full `om2` units from `cascade.om` into `flywheel.om` will convert live Tier-2 wins directly into self-training RLVR pairs.
