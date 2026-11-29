# Lean 4 Droid Proof Ledger (`docs/proofs/`)

Kernel-verified on DGX Spark with **`leanprover/lean4:v4.36.0`** (`-DwarningAsError=true`):
- **Total theorems proved in this repository:** `69 / 69` across 5 Lean 4 modules
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`)
- `broken_model_controls` (`negative_controls: PASS`): all broken-model negative controls refuted (proving non-vacuity)

---

## 1. `OmkBaseProofs.lean` (`38 / 38` theorems, `8` negative controls)

- **Zero-Header Wire (`telepathy.om`):** `raddr_verb_roundtrip`, `raddr_sort_roundtrip`, `raddr_slot_roundtrip`, `raddr_injective`
- **Hardware `rkey` / `SMMUv3` Aperture Isolation:** `ask_offer_peer_cannot_graft_basis`, `ask_offer_peer_cannot_write_kv`
- **64-bit Lattice CAS Monotonicity & Admission:** `bb_cas_never_admits_unverified`, `bb_cas_monotone_cost`
- **Gate 64 Motif Arity & Sort Soundness:** `gate64_accepts_valid_sass_kernel`
- **Single-Op `ATOMG.E.MIN.U64` Semilattice (`vfio_council.om`):** `latticeWordCost_pack`, `atomg_min_never_admits_unverified`, `atomg_min_monotone_cost`, `atomg_min_comm`, `atomg_min_assoc`
- **Holographic 10,240-Bit VSA Blackboard & CAS Bridge (`holo_blackboard.om`):** `holo_bind_self_inverse`, `holo_bind_left_inverse`, `holo_cas_rejects_over_cap`, `holo_cas_rejects_low_margin`, `holo_cas_rejects_forged_hash`, `holo_cas_monotone_cost`
- **Level-4 E-Graph Equational Quotienting (`omkc_egraph.om` / EGP3):** `eg_fma_comm_quotient_sound`, `eg_add_zero_mul_one_sound`, `eg_sub_self_xor_self_sound`, `eg_mul_pow2_shl_sound`, `eg_semantic_id_congruent`
- **Exact Zero-Float Ring (`UOR` + `AQM`) & Lossless 4 KiB `vRAM` (`exact_ring_vram.om`):** `uor_merkle_delta_exact`, `aqm_hadamard_preserves_norm_doubled`, `aqm_t_gate_preserves_norm`, `vram_fill_roundtrip`, `vram_admit_rejects_mismatch`
- **Broken-Model Negative Controls (`8/8`):** `neg_ctrl_overprivileged_mask_breaks_isolation`, `neg_ctrl_buggy_cas_regresses_cost`, `neg_ctrl_gate64_rejects_unclosed_omma`, `neg_ctrl_gate64_rejects_cross_sort_injection`, `neg_ctrl_uninverted_vmask_prefers_weaker_verifier`, `neg_ctrl_uncapped_holo_admits_noise`, `neg_ctrl_unsound_eg_rewrites_refuted`, `neg_ctrl_aqm_drift_and_vram_tamper`

## 2. `OmzSymplectic.lean` (`7 / 7` theorems)

- `OMZ01` variational generator totality, symplectic Jacobian `det = 1`, and Noether `SO(2)` conservation laws (see [`receipts/D1_D4_OMZ01_OMH01_20261128.md`](../../receipts/D1_D4_OMZ01_OMH01_20261128.md)).

## 3. `OmhSoundness.lean` (`6 / 6` theorems)

- `OMH01` Goldilocks $\mathbb{F}_{p^2}$ 16-byte holographic DAG witness collision bound ($\le 2^{-110}$), `100%` 1-bit tamper refusal, and $O(\log T)$ Koopman-NTT time-jumper soundness (see [`receipts/D1_D4_OMZ01_OMH01_20261128.md`](../../receipts/D1_D4_OMZ01_OMH01_20261128.md)).

## 4. `OmkpV2StarkEdge.lean` (`5 / 5` theorems, `3/3` negative controls)

- `omkp_v2_packet_fits_128k` — exact `100,381`-byte `OMKP v2` STARK packet fits within `131,072`-byte `MAX_PKT_BYTES < 135,168`-byte `REQ_CAP`
- `fri_eval_domain_colinearity_exact` — zero-inversion FRI colinearity identity
- `air_transition_quotient_sound` — zero-inversion Fibonacci AIR quotient identity
- `omkp_v2_128bit_soundness` — `proven_johnson_bits = 102 >= 100`, `conjectured_soundness_bits = 204 >= 128`, `extension_degree = 8 >= 2`
- `neg_ctrl_v2_gates_85_86_87` — `broken_model_controls` proving distinct rejection codes `85` (Merkle/header), `86` (FRI colinearity), and `87` (AIR quotient) all map to `HTTP 403` (see [`receipts/V1_SOVEREIGN_SCIENCE_COUNCIL_20261128.md`](../../receipts/V1_SOVEREIGN_SCIENCE_COUNCIL_20261128.md)).

## 5. `MrMoeDroidCascade.lean` (`13 / 13` theorems, `4/4` negative controls)

- **Async Causal-Lag `1:1 / 1:4 / 1:16` Scheduler:** `async_droid_schedule_constant_7`, `sync_droid_schedule_burst_28`, `causal_lag_strict_dag`
- **`OM4` $4 \times 4$ Signed Orthogonal Rotor State:** `om4_rotor_preserves_sq_norm`, `om4_rotor_inv_roundtrip`
- **Causal `RG` Surprise Gate & `T-002` Hygiene:** `t002_unsigned_stop_demotes_to_inspect`, `prefix_compact_monotone`
- **Zero-Drift Exact-Integer Feistel Undo Ledger:** `feistel_droid_roundtrip_exact`, `feistel_trajectory_zero_drift`
- **Broken-Model Negative Controls (`4/4`):** `neg_ctrl_zero_lag_self_loop`, `neg_ctrl_frozen_state_fails_scope_flip`, `neg_ctrl_unsigned_stop_promotion_unsound`, `neg_ctrl_lossy_quant_irreversible` (see [`receipts/MRMOE_DROID_EXPANSION_20261129.md`](../../receipts/MRMOE_DROID_EXPANSION_20261129.md)).
