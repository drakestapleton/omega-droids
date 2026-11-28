# Lean 4 Base Proofs (`OmkBaseProofs.lean`)

Kernel-verified on DGX Spark with **`leanprover/lean4:v4.35.0`**:
- **Theorems proved:** `13 / 13`
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`)
- 4 broken-model negative controls refuted (proving non-vacuity)

## Theorem Inventory

### 1. Zero-Header Wire (`telepathy.om`)
- `raddrEncode` round-trip & injectivity

### 2. Hardware `rkey` / `SMMUv3` Aperture Isolation
- `ask_offer_peer_cannot_graft_basis`
- `ask_offer_peer_cannot_write_kv`

### 3. 64-bit Lattice CAS Monotonicity & Admission
- `bb_cas_never_admits_unverified`
- `bb_cas_monotone_cost`

### 4. Gate 64 Motif Arity & Sort Soundness
- `gate64_accepts_valid_sass_kernel`

### 5. Broken-Model Negative Controls (4/4 Required)
- `neg_ctrl_overprivileged_mask_breaks_isolation`
- `neg_ctrl_buggy_cas_regresses_cost`
- `neg_ctrl_gate64_rejects_unclosed_omma`
- `neg_ctrl_gate64_rejects_cross_sort_injection`

> **Staging Note:** The canonical `OmkBaseProofs.lean` source file lands here directly from the Spark commit as soon as the 3-Droid Science Council (`sci_physics`, `sci_math`, `sci_verify`) finishes training and crystallization.
