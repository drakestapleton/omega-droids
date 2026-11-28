# Lean 4 Base Proofs (`OmkBaseProofs.lean`)

Kernel-verified on DGX Spark with **`leanprover/lean4:v4.36.0`** (`-DwarningAsError=true`):
- **Theorems proved:** `38 / 38`
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`)
- `8` broken-model negative controls refuted (proving non-vacuity)

## Theorem Inventory

### 1. Zero-Header Wire (`telepathy.om`)
- `raddr_verb_roundtrip`, `raddr_sort_roundtrip`, `raddr_slot_roundtrip`, `raddr_injective`

### 2. Hardware `rkey` / `SMMUv3` Aperture Isolation
- `ask_offer_peer_cannot_graft_basis`
- `ask_offer_peer_cannot_write_kv`

### 3. 64-bit Lattice CAS Monotonicity & Admission
- `bb_cas_never_admits_unverified`
- `bb_cas_monotone_cost`

### 4. Gate 64 Motif Arity & Sort Soundness
- `gate64_accepts_valid_sass_kernel`

### 5. Single-Op `ATOMG.E.MIN.U64` Semilattice (`vfio_council.om`)
- `latticeWordCost_pack`, `atomg_min_never_admits_unverified`, `atomg_min_monotone_cost`, `atomg_min_comm`, `atomg_min_assoc`

### 6. Holographic 10,240-Bit VSA Blackboard & CAS Bridge (`holo_blackboard.om`)
- `holo_bind_self_inverse`, `holo_bind_left_inverse`
- `holo_cas_rejects_over_cap`, `holo_cas_rejects_low_margin`, `holo_cas_rejects_forged_hash`, `holo_cas_monotone_cost`

### 7. Level-4 E-Graph Equational Quotienting (`omkc_egraph.om` / EGP3)
- `eg_fma_comm_quotient_sound`, `eg_add_zero_mul_one_sound`, `eg_sub_self_xor_self_sound`, `eg_mul_pow2_shl_sound`, `eg_semantic_id_congruent`

### 8. Exact Zero-Float Ring (`UOR` + `AQM`) & Lossless 4 KiB `vRAM` (`exact_ring_vram.om`)
- `uor_merkle_delta_exact`, `aqm_hadamard_preserves_norm_doubled`, `aqm_t_gate_preserves_norm`, `vram_fill_roundtrip`, `vram_admit_rejects_mismatch`

### 9. Broken-Model Negative Controls (8/8 Required)
- `neg_ctrl_overprivileged_mask_breaks_isolation`
- `neg_ctrl_buggy_cas_regresses_cost`
- `neg_ctrl_gate64_rejects_unclosed_omma`
- `neg_ctrl_gate64_rejects_cross_sort_injection`
- `neg_ctrl_uninverted_vmask_prefers_weaker_verifier`
- `neg_ctrl_uncapped_holo_admits_noise`
- `neg_ctrl_unsound_eg_rewrites_refuted`
- `neg_ctrl_aqm_drift_and_vram_tamper`
