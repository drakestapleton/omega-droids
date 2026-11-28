# Level-4 E-Graph Equational Quotienting Receipt (`2026-11-28`)

- **Module:** `omega-helix/tools/omkc/omkc_egraph.om` (Interplane `18dbd72`, GitHub `a682a2c`)
- **Proofs:** `docs/proofs/OmkBaseProofs.lean` (`32/32` theorems, `leanprover/lean4:v4.36.0`, `-DwarningAsError=true`, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` and `[]`, `broken_model_controls` / `negative_controls`: 7/7 broken-model negative controls refuted including `neg_ctrl_unsound_eg_rewrites_refuted`)
- **Scope:** Pure seeded-`OM-2` host execution on **Apple Silicon macOS ARM64** (`omc-macos`) and **DGX Spark AArch64** (`~/omega-mv/seed/out/omc`). Live 48-SM GB10 VFIO GPU execution is **`NOT_RUN`** (tracked separately under `vfio_council.om`).

## Verified Bit-Identical Output (macOS ARM64 & DGX Spark AArch64)

```text
OMKC_EGRAPH_LEVEL4_SELF_TEST
  fma_comm_quotient PASS sem_id_eq=1 cost_before=5 cost_after=2 sem_id=0xbca164a74e4b1b4f
  shl_annihilate_quotient PASS sem_id_eq=1 cost_before=6 cost_after=1 sem_id=0x26ae31a325e2d672
  concrete_eval_4envs PASS mismatches=0
  neg_ctrl_shl_oob PASS k=64 refused=1
  neg_ctrl_mul_nonpow2 PASS mul3_vs_shl1_distinct=1
  neg_ctrl_forged_add_to_mul PASS rejected rc=72
OMKC_EGRAPH_LEVEL4: PASS
```

- **Spark AArch64 binary SHA-256:** `067374b8831582d0bd011d85a02e31abeb0ec95cd0a64e9ee506c72c1d4319a1`

## Equational Quotienting & Negative Controls

| Check | Result | Lean 4 Theorem |
|---|---|---|
| FMA + commutativity + identity (`add(mul(a,b), c)` / `add(c, mul(b,a))` / `add(add(mul(a,b), 0), c)`) | Collapsed into 1 e-class & `sem_id=0xbca164a74e4b1b4f`, SM121 cost `5 → 2` | `eg_fma_comm_quotient_sound`, `eg_add_zero_mul_one_sound`, `eg_semantic_id_congruent` |
| Strength reduction + annihilation (`add(mul(x, 8), sub(y, y))` vs `add(0, shl(x, 3))`) | Collapsed into 1 e-class & `sem_id=0x26ae31a325e2d672`, SM121 cost `6 → 1` | `eg_mul_pow2_shl_sound`, `eg_sub_self_xor_self_sound` |
| Concrete evaluation across 4 SSA environments | `0` mismatches in 64-bit wrapping arithmetic | — |
| Out-of-bounds shift (`k=64`), non-power-of-two `mul(x, 3)`, forged `add → mul` | Refused / kept distinct / caught (`rc=72`) | `neg_ctrl_unsound_eg_rewrites_refuted` |
