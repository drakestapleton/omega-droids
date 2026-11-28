# Holographic VSA Blackboard Receipt (`2026-11-28`)

- **Module:** `omega-helix/tools/omkc/holo_blackboard.om` (Interplane `5510846`, GitHub `dbdea61`)
- **Proofs:** `docs/proofs/OmkBaseProofs.lean` (`26/26` theorems, `leanprover/lean4:v4.36.0`, `-DwarningAsError=true`, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` and `[]`, `broken_model_controls` / `negative_controls`: 6/6 broken-model negative controls refuted including `neg_ctrl_uncapped_holo_admits_noise`)
- **Scope:** Pure seeded-`OM-2` host execution on **Apple Silicon macOS ARM64** (`omc-macos`) and **DGX Spark AArch64** (`~/omega-mv/seed/out/omc`). Live 48-SM GB10 VFIO GPU execution is **`NOT_RUN`** (tracked separately under `vfio_council.om`).

## Verified Bit-Identical Output (macOS ARM64 & DGX Spark AArch64)

```text
HOLO_BLACKBOARD_VSA10240_SELF_TEST
  geometry PASS dim=10240 words=160 cell_bytes=1280 max_bundle=5
  bind_self_inverse PASS 0_bit_diff=1
  holo_bundle_recall PASS roles=3/3 sym_dist=2573 pot_dist=2547 scheme_dist=2554 min_gap=2445
  noise_5pct_512flips PASS recovered=3/3 max_dist=2851
  holo_cas_collapse PASS winner_cost=19 vmask=7 whash=0x10d5b928
  neg_ctrl_bundle_cap PASS k=6 rejected rc=51
  neg_ctrl_wrong_role PASS bogus_dist=5026 rejected rc=52
  neg_ctrl_dag_hash_mismatch PASS forged_hash rejected rc=53
  neg_ctrl_unverified_cas PASS vmask0_drop=1 higher_cost_drop=1
HOLO_BLACKBOARD: PASS
```

- **Spark AArch64 binary SHA-256:** `db3052fcedc47c19a5969de301439cc6fbc0312faf8deb55e766eab1d0b3f452`

## Fail-Closed Invariants & Negative Controls

| Invariant | Guard | Negative Control Result |
|---|---|---|
| 10,240-bit XOR self-inverse | `hv_bind(hv_bind(role, motif), role) == motif` | `0_bit_diff=1` (`holo_bind_self_inverse`) |
| Hard bundle capacity cap | `1 <= bundle_cnt <= 5` | `k=6` rejected with `rc=51` (`holo_cas_rejects_over_cap`, `neg_ctrl_uncapped_holo_admits_noise`) |
| SNR margin & gap floor | `best_dist <= 3200` and `sec_dist - best_dist >= 400` | Bogus role (`dist=5026`) rejected with `rc=52` (`holo_cas_rejects_low_margin`) |
| Exact `.omk` DAG hash match | Reconstructed `(sym, pot, scheme)` FNV-1a `whash == exp_whash` | Forged hash rejected with `rc=53` (`holo_cas_rejects_forged_hash`) |
| Monotonic 64-bit Lattice CAS | `vmask > 0`, `cost < 65535`, `offer < cur` | `vmask=0` and `cost=55` dropped (`holo_cas_monotone_cost`) |
