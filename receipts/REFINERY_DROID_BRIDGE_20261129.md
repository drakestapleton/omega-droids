# `omega-refinery` ↔ Omega Droids Integration Receipt (`2026-11-29`)

- **Date:** `2026-11-29`
- **Repositories:**
  - `omega-refinery` (Interplane `spark:git/omega-refinery.git` / [Forge](https://interplane.io/forge/), mirror [`github.com/drakestapleton/omega-refinery`](https://github.com/drakestapleton/omega-refinery))
  - `omega-droids` (Interplane `spark:git/omega-droids.git` / [Forge](https://interplane.io/forge/), mirror [`github.com/drakestapleton/omega-droids`](https://github.com/drakestapleton/omega-droids))
- **Zero English Internals / Zero TinyStories:** All droid-to-droid routing uses 24-byte binary `OMKP` v2 frames + `T-002` Trinary wake frames and `OLLMSP02` W4 crystallized strands (never `:18097` TinyStories).

---

## 1. Crystallized Specialist Strand (`refinery_math.sp2`, `OLLMSP02` W4)

- **Host:** `spark-b87b` (CPU cores `2–19`, `nice 10`, zero GPU wake)
- **Base Checkpoint:** `~/.local/opt/ollm/omega-llm-15.8m-om2.ck` (`champ_r17_p21_h2315347.ck`, `V=4096`)
- **Corpus:** Pure seeded-OM-2 `omega-refinery` sources (`36,113` bytes → `17,893` BPE tokens via `omega4096.bin`)
- **Artifact (stored locally on Spark under `~/.local/share/omega-droids/strands/refinery_math.sp2`, never committed to git):**
  - **Size:** `18,512` bytes (`OLLMSP02` W4)
  - **SHA-256:** `189a24154b0b3f835684d6cd45fca574fef08dcf454cae3faecb2adbe1dbe510`
  - **Crystallization (`ollm spcryst`):** `SPCRYST 8 384 64 1 4 1024 3768347 1860487 18432 18836` (`3.768 -> 1.860` loss)
  - **Evaluation (`ollm spweval`):** `SPWEVAL 1 1 8 2352317 1920218 2770289` (`2.352 -> 1.920` eval loss)
  - **1-Bit Tamper Negative Control:** Flipping 1 bit at byte `64` rejected with **`TAMPER_RC=61`** (`REFINERY_STRAND_CRYSTAL: PASS`)

---

## 2. Pure-OM-2 Omegese Wire Bridge (`src/refinery_droid_bridge.om`)

- **Static Binary:** `refinery-droid-bridge` (`3,036`-byte static AArch64 ELF, SHA-256 `4ff7182201a1e6a3c26b8f25e4fe73186a4c285f78431905e2bfbd73466bf521`, compiled by pinned `omc` `28fca13d...`, zero C / zero `libc`)
- **Role Bitmask Routing (`OMKP` v2 24-byte binary header):**
  - **Track 1 ($4 \times 4$ matmul `< 49`) & Track 2 (NIST ML-KEM `3,329` / ML-DSA `8,380,417`):** `mask = 13` (`sci_math | sci_verify | refinery_math`)
  - **Track 3 (4-byte carry optimizer):** `mask = 12` (`sci_verify | refinery_math`)
  - **Track 4 (4D Yang–Mills `INV-4` falsifier):** `mask = 14` (`sci_physics | sci_verify | refinery_math`)
- **Selftest Output:** `T-002|OMKP2|pos=4|neg=1|status=+1` (`4/4` tracks encode/verify PASS, `1/1` 1-bit wire tamper negative control rejected with `rc=-4`).

---

## 3. Lean 4 Permanent Sealer Link

- Every survivor routed through `sci_verify` is sealed by `omega-refinery/proofs/RefinerySeal.lean` (`11/11` theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `5/5` broken-model negative controls rejected).
