# Science Droid Council v2 Receipt: `sci_bio`, `sci_evidentia`, and `sci_adversary` (`2026-12-12`)

**What this unlocks:** The Sovereign Science Council expands from 3 core math/physics/verification droids (`sci_physics`, `sci_math`, `sci_verify`) to a **6-droid council** adding dedicated oncology/systems biology (`sci_bio`), formal proof kernel and epistemic certificate gating (`sci_evidentia`), and red-team falsification (`sci_adversary`). Each new specialist runs on CPU-only Grace ARMv9 with zero English internals, packs `100%` of its verified Pure-OM-2 corpus into compressed `.omg` (`V=256`) and `.omk` (`V=1024`) motif DAGs, crystallizes into a `3,664 B` (`3.6 KB`) `OLLMSP02` W4 `.sp2` strand that improves held-out BPB on `spweval`, generates `10/10` (`100%`) `omc`-compiling `.om` programs under grammar-guided sampling, refuses 1-bit strand tampering fail-closed (`exit 61`), enforces the `OMKP` ingress firewall (`exit 61/62/63` negative controls), and completes a live 6-droid non-English `OMKP` + `T-002` exchange.

## 1. Execution Scope & Pinning

- **Host / Compute Scope:** DGX Spark Grace ARMv9 CPU only (`ollm` parallel `K=4` CPU workers, `G=4, B=4`, effective batch `16`, `200` steps; zero accelerator claims, zero TinyStories `:18097` / `omega-v2.ck`).
- **Pure Seeded `OM-2` Toolchain (zero C/gcc, zero Python, zero shell compute):**
  - Pinned `omc`: `~/omega-mv/seed/out/omc` (`sha256: 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
  - Pinned `ollm`: `~/.local/opt/omega-helix/bin/ollm` (`sha256: 8191f94462e25382aa10db3737a73119480bed909a506b68a1111fa43a4bf024`)
  - Pinned `omkc`: `~/work/omk-seed-helix/omkc` (`sha256: a1f1520b68ce7990675c6ad63914a8fddc5becaed24d61d5303dbef86c1b2964`)
- **Committed Pure-OM-2 Generators & Auditors (`omega-inspector scan --strict --json` CLEAN `rc=0`, `call_cycles=0`, `0` hazards):**
  - `train/src/sci_council_synth.om` (`sha256: c6a78f452bfb143b8ba471b64577d4c32df1a2ac8510ebc6d41dc30cb6e004a4`): emits `920` verified domain `.om` micro-programs (`320` `sci_bio`, `300` `sci_evidentia`, `300` `sci_adversary`).
  - `train/src/sci_council_tools.om` (`sha256: 9fd5e1c26bfeddb13338378f2c2654efb899958c5be309b2fc43029be23f9f61`): deterministic 90/10 `.omg` splitter, 1-bit tamper generator for negative controls, and non-English `T-002|ocb2:` wire logger.
  - `train/src/sci_council_exchange.om` (`sha256: 111c53269b0b9789102a1deb1a7cb5e259584933fa9ced87cd41352f0709e034`): emits all 6 live council exchange `.om` rules.
- **Binary Policy:** Zero `.ck`, `.sp`, `.sp2`, or `.tok` files are committed to git. Trained `566,400`-param `OLLMCK02` checkpoints live on Spark under `~/work/science-droids-v2/` (`13,593,720 B` each); crystallized `3,664 B` `OLLMSP02` W4 strands live under `~/.local/share/omega-droids/strands/`.

## 2. Corpus Verification & `.om` -> `.omg` -> `.omk` Compression (`920/920` = `100%`)

Every synthesized `.om` program compiled cleanly with pinned `omc` (`920/920`), packed cleanly via `ollm omg pack` into `V=256` De Bruijn AST streams (`920/920`), split deterministically `90%/10%` across all domain families into `train.omg` / `held.omg`, packed into Level-3 `OMK01` (`V=1024`) motif DAGs via `omkc pack`, passed bit-exact `omkc verify`, and passed `omkc frame` + `omkc gate`:

| Science Droid | Domain Families | Verified `.om` Corpus | `omc` + `omg pack` | `train.omg` / `held.omg` | `train.omk` (`OMK01`) | Compression (`.om` -> `.omk` / `.omg` -> `.omk`) | `OMKP` Wire Frame (`omkc gate`) |
| --- | --- | ---: | ---: | --- | ---: | --- | --- |
| **`sci_bio`** | 7 (`hill_flux`, `cutset_cov`, `sel_guard`, `adapt_steer`, `pk_decay`, `pocket_score`, `turing_hold`) | `320` (`82,631 B`) | `320/320` (`100%`) | `37,141 B` (`288`) / `4,113 B` (`32`) | `2,701 B` (`650` toks, `468` motifs) | `30.6x` / `13.8x` | `PASS` (`837 B`, `verb=0`, `0xbe2ad6b74db8b85e`) |
| **`sci_evidentia`** | 6 (`cic_level`, `strict_pos`, `axiom_mask`, `lat_meet`/`lat_admit`, `critique_prop`, `reval_chain`) | `300` (`66,225 B`) | `300/300` (`100%`) | `24,345 B` (`270`) / `2,705 B` (`30`) | `1,789 B` (`599` toks, `256` motifs) | `37.0x` / `13.6x` | `PASS` (`773 B`, `verb=0`, `0x687faba667c438d4`) |
| **`sci_adversary`** | 6 (`op_drift`, `swap_iso`, `cross_guard`, `no_promo`, `grade_jump`, `poison_gate`) | `300` (`68,690 B`) | `300/300` (`100%`) | `30,551 B` (`270`) / `3,459 B` (`30`) | `1,784 B` (`569` toks, `264` motifs) | `38.5x` / `17.1x` | `PASS` (`736 B`, `verb=0`, `0xf28794c8783521c7`) |

Domain runtime smoke check across 7 compiled AArch64 ELFs (`bio_hill_contract rc=2`, `bio_sel_lowmgn rc=1`, `bio_sel_paness rc=2`, `evid_lat_jump rc=75`, `evid_lat_admit rc=4`, `adv_op_drift rc=81`, `adv_poison_catch rc=82`): **`7/7 PASS`**.

## 3. Training (`566,400` Params, `200` Steps), `OLLMSP02` W4 Strands (`3,664 B`), and Gates

Architecture matches `sci_physics`, `sci_math`, and `sci_verify`: `V=256, T=64, D=128, H=4, F=256, L=4`, effective batch `16` (`B=4, G=4, K=4` parallel Grace CPU workers), `SEED=42, TOTAL=200, LR=0.003`. Crystallization uses `ollm spcryst <ck> train.omg <out.sp2> 32 1000 4096 <sid> 4` (`3,664 B` exact).

| Science Droid | Held-Out Loss (`W=8` / Full `W`) | Held-Out BPB (`W=8` Step `0` -> `200`) | `spweval` (`W=8` Base -> Strand) | `spweval` BPB | `omg samp` -> `omc` | `OLLMSP02` W4 Strand (`3,664 B`) SHA-256 | Tamper Neg Ctrl | `OMKP` Neg Ctrls (`magic`/`bhash`/`verb`) |
| --- | --- | --- | --- | ---: | ---: | --- | --- | --- |
| **`sci_bio`** | `5.2307 -> 0.5267` (`W=64`: `5.2388 -> 0.5736`) | `7.5463 -> 0.7598` (`9.9x`) | `0.5267 -> 0.4898` (`-0.0369`) | **`0.7066`** | **`10/10` (`100%`)** | `02bb4e2248e4dd54dd236998a46ee742d3270c8f0bdac70f56aea656b0a16058` | `exit 61` PASS | `61 / 62 / 63` PASS |
| **`sci_evidentia`** | `5.2811 -> 0.4458` (`W=42`: `5.3486 -> 0.4396`) | `7.6191 -> 0.6431` (`11.8x`) | `0.4458 -> 0.3853` (`-0.0604`) | **`0.5559`** | **`10/10` (`100%`)** | `c3cad2c58c14818e5e85208c8e86316b3bf9245f39af4a39a817276f4123a6ae` | `exit 61` PASS | `61 / 62 / 63` PASS |
| **`sci_adversary`** | `5.3372 -> 0.3915` (`W=54`: `5.2420 -> 0.4033`) | `7.6999 -> 0.5648` (`13.6x`) | `0.3915 -> 0.3675` (`-0.0240`) | **`0.5302`** | **`10/10` (`100%`)** | `415acd42c07cea6a3ef6e626498c5f6df157759953a19368ab638ba03a303455` | `exit 61` PASS | `61 / 62 / 63` PASS |

Notes on `spweval`: Every one of the three `3,664 B` W4 crystals strictly lowered held-out cross-entropy and BPB over its own step-200 checkpoint (`sci_bio`: `0.7598 -> 0.7066`, `sci_evidentia`: `0.6431 -> 0.5559`, `sci_adversary`: `0.5648 -> 0.5302`), while `spcryst` calibration loss dropped `0.5632 -> 0.5134`, `0.3652 -> 0.3126`, and `0.3508 -> 0.3234` in `1.66-1.70 s` per strand on Grace CPU.

## 4. Live 6-Droid Sovereign Science Council Exchange (`OMKP` + `T-002` Non-English Wire)

All 6 verified Science Council strands (`sci_physics`, `sci_math`, `sci_verify`, `sci_bio`, `sci_evidentia`, `sci_adversary`) passed live `spweval` + 1-bit tamper refusal (`6/6 exit 61`), then executed a 6-turn non-English `OMKP` + `T-002|ocb2:` council round around a Pure-OM-2 oncology flux/selectivity proposal (`vmax=240, conc=60, kd=40, klo=160, rk=1800, mgn=30`):

| Turn | Droid | Artifact Unit | ELF `rc` | `.omg` `sem_id` | `OMKP` Bytes / Toks | `OMKP` `basis_hash` | `OMKP` SHA-256 (prefix) | Gate |
| ---: | --- | --- | ---: | --- | --- | --- | --- | --- |
| 1 | **`sci_bio`** | `proposal_sci_bio.om` | `0` | `8bf5adec12137575` | `127 B` / `82` | `0xeecb9f645ce1d831` | `b122414f9d283af9...` | `OMKP_GATE PASS` |
| 2 | **`sci_physics`** | `check_sci_physics.om` | `0` | `fe619ecb2924d5bf` | `108 B` / `67` | `0x4729f5c09c81141b` | `e5978a7049677e00...` | `OMKP_GATE PASS` |
| 3 | **`sci_math`** | `check_sci_math.om` | `0` | `c2c09ffb145093d9` | `97 B` / `58` | `0x3a35283ed91f9278` | `623ff9598b1f163a...` | `OMKP_GATE PASS` |
| 4 | **`sci_verify`** | `check_sci_verify.om` | `0` | `6b712a4ad5ea6de9` | `104 B` / `64` | `0xaea546275bc439d6` | `465be7799604c668...` | `OMKP_GATE PASS` |
| 5 | **`sci_adversary`** | `probe_sci_adversary.om` | `0` | `0a5426602916db86` | `117 B` / `74` | `0x52bb1440d6dc1de2` | `6b5861b209945e2d...` | `OMKP_GATE PASS` |
| 6 | **`sci_evidentia`** | `seal_sci_evidentia.om` | `0` | `f040414ae0104ab9` | `139 B` / `92` | `0x923f14899e810a74` | `8d105027d9ed822a...` | `OMKP_GATE PASS` |

### Adversarial & Non-Vacuity Negative Controls Executed Live
- **Proposal `OMKP` 1-Bit Wire Tamper (`omkc gate`):** magic flip -> `OMKP_GATE DROP code=61`; `basis_hash` flip -> `OMKP_GATE DROP code=62`; invalid verb `99` -> `OMKP_GATE DROP code=63` (`3/3 PASS`).
- **Rule Non-Vacuity Controls (compiled AArch64 ELFs):**
  - Mutating `sci_bio` proposal `rk=1800 -> 7500` (pan-essential boundary): rejected fail-closed with `rc=2`.
  - Mutating `sci_evidentia` seal `cnd=1 -> 0` while `open_critiques=3`: rejected fail-closed with `rc=78`.
  - Mutating `sci_evidentia` seal deps `(2, 2) -> (2, 3)` claiming `2` (`meet(2,3)=1 != 2`): rejected fail-closed with `rc=75`.
- **Non-English `T-002|ocb2:` Wire Transcript (`exchange.omw`, `sha256: b8f39c391f99dee914b2217caefca9973ece2f701e9051dcfaffa9ef7e2d9f42`):**

```text
T-002|ocb2:BIO_PROP|V=0|H=0xeecb9f645ce1d831|S=PASS|MAC=53c5dcc1e21618e1
T-002|ocb2:PHYS_CHK|V=0|H=0x4729f5c09c81141b|S=PASS|MAC=5288618276a60f25
T-002|ocb2:MATH_CHK|V=0|H=0x3a35283ed91f9278|S=PASS|MAC=105c91768342a33c
T-002|ocb2:VER_CHK|V=0|H=0xaea546275bc439d6|S=PASS|MAC=d1b48a25a9c5a8c4
T-002|ocb2:ADV_PROBE|V=0|H=0x52bb1440d6dc1de2|S=PASS|MAC=71080003eb1bbb8e
T-002|ocb2:ADV_NEG|V=4|H=0x000000000000003e|S=DROP_61_62_63|MAC=9228e5d0b872aae4
T-002|ocb2:EVID_SEAL|V=0|H=0x923f14899e810a74|S=PASS|MAC=fef9cea81366a7ea
```

## 5. Reproducibility

Run `bash verify_droids.sh` (or `sh verify_droids.sh`) from the repository root on DGX Spark to re-verify canonical `LICENSE` SHA-256, zero committed binary checkpoints, `receipts/SHA256SUMS.txt`, `omc` compilation + `omega-inspector scan --strict` of `train/src/sci_council_{synth,tools,exchange}.om`, exact `3,664 B` sizes and SHA-256 digests of all 6 `.sp2` strands, live `ollm spweval` + 1-bit tamper refusal (`exit 61`) on all 6 strands, and `omkc gate` positive + negative controls (`exit 61/62/63`) on all 6 `.omkp` frames.
