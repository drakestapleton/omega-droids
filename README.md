# Omega Droids

> **Public Lighthouse & Zero-Ask Pledge:** Nothing is for sale here. There is no login, no email wall, no waitlist, no tracker, and no telemetry. Every tool in the droid stack is pure seeded Omega (`.om`) with zero C, zero Python, and zero Docker on the runtime path.

**What this unlocks:** Cloud "bots" and "agents" burn API tokens passing English JSON to themselves behind prompt guardrails that break on edge cases. **Omega Droids** are tiny, hardware-isolated, science-driven workers that think in compact non-English math and AST crystals (`< 30 KB` `.sp2`), prove their safety boundaries in **Lean 4** before a byte moves, and translate to English only at the outer human boundary.

**The everyday analogy:** Cloud agents are a call center passing sticky notes across town every time a bolt needs tightening. Droids are calibrated lab instruments bolted directly to your own machine — speaking in compact wire signals (`Omegese` / `.omk` / `.omkp`), locked inside a silicon aperture (`SMMUv3` + `rkey` + `execpure`), and handing you a SHA-256 signed receipt when the run finishes.

---

## 1. Droids vs. Cloud Bots & Agents

| Dimension | Cloud "Bots / Agents" | **Omega Droids** |
|---|---|---|
| Internal language | Bloated English JSON over remote APIs | Non-English **Omegese** (`T-002` / `ocb2:` / `R45`), `.omg` AST streams, `.omk` motif DAGs; English only at the outer human boundary |
| Safety boundary | Prompt instructions & best-effort wrappers | **Lean 4 kernel-verified base** (`OmkBaseProofs.lean`: 38/38 theorems, `0 sorry`, 8 negative controls) + hardware `rkey`/`SMMUv3` aperture isolation + `execpure` Landlock/seccomp sandbox |
| Specialist footprint | Multi-GB opaque weights behind logins | **`< 30 KB` `OLLMSP02` (`.sp2`) crystallized strands** with cryptographic 1-bit tamper refusal (`rc=61`) |
| Execution model | Rented cloud GPUs with silent telemetry | Runs on hardware you own (DGX Spark GB10 + Apple Silicon MacBook); pull the network cable and it keeps running |

---

## 2. Lean 4 Rooted at the Base (`docs/proofs/OmkBaseProofs.lean`)

Kernel-verified on DGX Spark with **`leanprover/lean4:v4.36.0`** (`sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, 8 broken-model negative controls refuted):

| Group | Verified Theorems (38 Total) |
|---|---|
| **Zero-Header Wire (`telepathy.om`)** | `raddrEncode` round-trip & injectivity |
| **Hardware `rkey` / `SMMUv3` Isolation** | `ask_offer_peer_cannot_graft_basis`, `ask_offer_peer_cannot_write_kv` |
| **64-bit Lattice CAS & `ATOMG.E.MIN.U64`** | `bb_cas_never_admits_unverified`, `bb_cas_monotone_cost`, `latticeWordCost_pack`, `atomg_min_never_admits_unverified`, `atomg_min_monotone_cost`, `atomg_min_comm`, `atomg_min_assoc` |
| **Gate 64 Motif & Sort Soundness** | `gate64_accepts_valid_sass_kernel` |
| **10,240-Bit Holographic VSA Blackboard (`holo_blackboard.om`)** | `holo_bind_self_inverse`, `holo_bind_left_inverse`, `holo_cas_rejects_over_cap`, `holo_cas_rejects_low_margin`, `holo_cas_rejects_forged_hash`, `holo_cas_monotone_cost` |
| **Level-4 E-Graph Quotienting (`omkc_egraph.om`)** | `eg_fma_comm_quotient_sound`, `eg_add_zero_mul_one_sound`, `eg_sub_self_xor_self_sound`, `eg_mul_pow2_shl_sound`, `eg_semantic_id_congruent` |
| **Exact Zero-Float Ring & 4 KiB vRAM (`exact_ring_vram.om`)** | `uor_merkle_delta_exact`, `aqm_hadamard_preserves_norm_doubled`, `aqm_t_gate_preserves_norm`, `vram_fill_roundtrip`, `vram_admit_rejects_mismatch` |
| **8 Broken-Model Negative Controls** | `neg_ctrl_overprivileged_mask_breaks_isolation`, `neg_ctrl_buggy_cas_regresses_cost`, `neg_ctrl_gate64_rejects_unclosed_omma`, `neg_ctrl_gate64_rejects_cross_sort_injection`, `neg_ctrl_uninverted_vmask_prefers_weaker_verifier`, `neg_ctrl_uncapped_holo_admits_noise`, `neg_ctrl_unsound_eg_rewrites_refuted`, `neg_ctrl_aqm_drift_and_vram_tamper` |

See [`docs/proofs/README.md`](docs/proofs/README.md), [`receipts/HOLO_BLACKBOARD_20261128.md`](receipts/HOLO_BLACKBOARD_20261128.md), [`receipts/OMKC_EGRAPH_LEVEL4_20261128.md`](receipts/OMKC_EGRAPH_LEVEL4_20261128.md), and [`receipts/EXACT_RING_VRAM_20261128.md`](receipts/EXACT_RING_VRAM_20261128.md).

---

## 3. The 3-Droid Science Council (`sci_physics`, `sci_math`, `sci_verify`) — VERIFIED (`omega-helix` `9e42e31`)

Trained on **`1,025` `omc`-verified pure `.om` scientific programs** packed exclusively into compressed `.omg` (`OMGC`, `V=256`) and Level-3 `.omk` (`OMK01`, `V=1024`) on DGX Spark (`566,400` params each, `200` steps). Every droid achieved **`10/10` (`100%`) `omc` compile validity**, crystallized into a **`3,664 B` (`3.6 KB`) `OLLMSP02` W4 strand**, passed 1-bit tamper refusal (`exit 61`), and passed the `OMKP` firewall:

| Droid | Corpus | `.omg` → `.omk` | Held-Out Loss | `omc` Compile | `OLLMSP02` W4 (`3,664 B`) | `spweval` BPB | Status |
|---|---|---|---|---|---|---|---|
| **`sci_physics`** | `524` (`83,103 B`) | `37.9×` | `5.3938 → 0.1644` | **`10/10` (`100%`)** | `3cd33ae784de7c1e...4d785a23` | `0.2377` | **`SPARK-VERIFIED`** (`exit 61` + `OMKP` ok) |
| **`sci_math`** | `257` (`52,624 B`) | `37.2×` | `5.3954 → 0.1597` | **`10/10` (`100%`)** | `935665335e68c836...751c2133` | `0.2171` | **`SPARK-VERIFIED`** (`exit 61` + `OMKP` ok) |
| **`sci_verify`** | `244` (`42,299 B`) | `27.3×` | `5.3201 → 0.1976` | **`10/10` (`100%`)** | `86100527d820764f...5033b1b1` | `0.2823` | **`SPARK-VERIFIED`** (`exit 61` + `OMKP` ok) |

Full receipt: [`receipts/SCIENCE_DROID_COUNCIL_20261128.md`](receipts/SCIENCE_DROID_COUNCIL_20261128.md) · Lean 4 source: [`docs/proofs/OmkBaseProofs.lean`](docs/proofs/OmkBaseProofs.lean) (`sha256: 948fd90b...46dc584d`).

> **Binary Policy:** Never commit `.ck`, `.sp`, or `.sp2` binary checkpoints to git. Crystallized `.sp2` strands are published on **Interplane Strand Exchange** (`https://interplane.io/strands/`); this repository commits only text receipts and SHA-256 digests.

---

## 4. The 6 Canonical Formats ([`docs/FORMATS.md`](docs/FORMATS.md))

| Extension | Magic / Spec | Role |
|---|---|---|
| **`.om`** | Seeded OM-2 source | Human-readable Omega source viewport |
| **`.omg`** | `OMGC` (`V=256`) | Canonical De Bruijn AST token stream (`ollm omg pack/decode/samp`, `O(1)` bitmask) |
| **`.omk`** | `OMK01` (`V=1024`) | Hierarchical Re-Pair motif DAG (`16 B` header + `4 B`/motif table + 10-bit packed tokens, `basis_hash`-sealed) |
| **`.omkp`** | `OMKP` (`24 B` hdr) | Droid wire frame over `.omk` (`Gate 62/63/64`); zero-header RDMA fabric = `telepathy.om` |
| **`.omds`** | `OMDS01` | General dataset/trace container (git commits/diffs/JSONL) — never conflate with `.omk` |
| **`.sp2`** | `OLLMSP02` | `< 30 KB` W4 crystallized droid strand (`spcryst`, 1-bit tamper refusal `rc=61`) |

---

## 5. Pinned Companion Repositories & Silicon Receipts

| Repository | Pinned Commit | Verified Capability |
|---|---|---|
| [`omega-helix`](https://github.com/drakestapleton/omega-helix) | `a11fedd` | D1–D4 (`omkc.om` Gate 64 direct, `council_vfio_gen1.om`, `omz_unfold.om` `OMZ01`, `omh_resonance.om` `OMH01`), `51/51` Lean 4.36.0 proofs (`OmkBaseProofs` + `OmzSymplectic` + `OmhSoundness`), `holo_blackboard.om`, `omkc_egraph.om`, `exact_ring_vram.om` |
| `omega-fleet` *(Interplane)* | `b6a0677` | `0.938 ms` `execpure` sandbox, `3.65 us` `OMEGA-MEMO` hit, `3.11 ms` 3-of-4 BFT quorum, `192,566 frames/sec` HMAC-SHA256 `ocb2:` wake |
| [`omega-resir`](https://github.com/drakestapleton/omega-resir) | `0660f75` | `resir_bot` / `resir_bot_linux` Tier-0 deterministic auditor (`< 5 ms`, 0 LLM tokens), `OMCG01` refusal, `OMBTJ01` undo journal |
| [`omega-refinery`](https://github.com/drakestapleton/omega-refinery) | `1ead4a4` | 24/7 pure-OM-2 Formula & Kernel Refinery (`refinery-droid-bridge` `OMKP` v2 / `T-002` non-English router + `18,512 B` `OLLMSP02` W4 `refinery_math.sp2` strand `rc=61` tamper check + `11/11` Lean 4 theorems in `RefinerySeal.lean`, [`receipts/REFINERY_DROID_BRIDGE_20261129.md`](receipts/REFINERY_DROID_BRIDGE_20261129.md)) |

---

## 6. Two Columns: Verify It Yourself Today vs. What Is NOT Run Yet

| Verify It Yourself Today | What Is Honest-to-God NOT Run Yet |
|---|---|
| Run `sh verify_droids.sh` to check canonical `LICENSE` SHA-256, `docs/FORMATS.md`, `docs/proofs/OmkBaseProofs.lean` (`38/38`), `receipts/SCIENCE_DROID_COUNCIL_20261128.md`, `receipts/HOLO_BLACKBOARD_20261128.md`, `receipts/OMKC_EGRAPH_LEVEL4_20261128.md`, `receipts/EXACT_RING_VRAM_20261128.md`, `receipts/GB10_LIVE_VFIO_20261128.md` (`936.58 TFLOP/s` on 48 SMs, `XID_DELTA=0`), and `receipts/SHA256SUMS.txt`. | **Physical multi-node RDMA fabric soak** of `telepathy.om` across separate physical hosts and **end-to-end 3-droid council dispatch** inside `vfio_council.om`: `NOT_RUN`. |

---

## License & Notice

Licensed under **`Apache-2.0 WITH LLVM-exception`** (see [`LICENSE`](LICENSE) and [`NOTICE`](NOTICE)).
Website: [aienos.com/droids](https://www.aienos.com/droids/) · Forge: [interplane.io/forge](https://interplane.io/forge/) · GitHub: [omega-droids](https://github.com/drakestapleton/omega-droids)
