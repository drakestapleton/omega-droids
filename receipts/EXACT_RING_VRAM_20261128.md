# Exact Zero-Float Ring (`UOR` + `AQM`) & Lossless 4 KiB `vRAM` Receipt (`2026-11-28`)

- **Module:** `omega-helix/tools/omkc/exact_ring_vram.om` (Interplane `024a252`, GitHub `c43c0d2`)
- **Proofs:** `docs/proofs/OmkBaseProofs.lean` (`38/38` theorems, `leanprover/lean4:v4.36.0`, `-DwarningAsError=true`, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` and `[]`, `broken_model_controls` / `negative_controls`: 8/8 broken-model negative controls refuted including `neg_ctrl_aqm_drift_and_vram_tamper`)
- **Scope:** Pure seeded-`OM-2` host execution on **Apple Silicon macOS ARM64** (`omc-macos`) and **DGX Spark Grace AArch64** (`~/omega-mv/seed/out/omc`). Live 48-SM GB10 VFIO GPU execution is **`BLOCKED_HARDWARE` (stock ACPI IORT `flags=0x00000010` / `remap_permitted=0` on current boot; `/boot/acpi-iort-override.cpio` staged for next planned reboot)**.

## Verified Bit-Identical Output (macOS ARM64 & DGX Spark AArch64)

```text
EXACT_RING_VRAM_SELF_TEST
  uor_merkle_delta_matmul PASS entries=16 diff=0 c00=78756
  aqm_cyclotomic_HTH PASS k=2 norm=4 target=4
  vram_4kib_sparse_strand PASS raw=4096 enc=148 fnv64=0x726762191301a865
  neg_ctrl_uor_drift PASS perturbed_diff=1 rc=81
  neg_ctrl_aqm_norm_drift PASS perturbed_norm=7 rc=82
  neg_ctrl_vram_tamper PASS bad_mode_drop=1 bitflip_drop=1 rc=84
EXACT_RING_VRAM: PASS
```

- **Spark AArch64 binary SHA-256:** `32e289a7e37011acd1b89d6d2972ce80311208995222e353d9414ec329d12fd6`
- **Spark GB20B Read-Only BAR0 Silicon Health (verified same session):** `BOOT_0=0x1bb000a1`, `BOOT_42=0x1bba1000`, `FWSEC_0x5e0=0x000000ff`, `FAULT_ST=0x00000000` (`SYSFS_RESOURCE0_READONLY_NOT_VFIO`).

## Zero-Float Invariants & Negative Controls

| Substrate | Verified Invariant | Negative Control | Lean 4 Theorem |
|---|---|---|---|
| **UOR Ring (`Z/2^64Z`)** | `C_old + (A_new - A_old) * W^T == A_new * W^T` (`16/16` entries, `0` diff) | `+1` delta drift caught (`rc=81`) | `uor_merkle_delta_exact` |
| **AQM Ring (`Z[zeta_8]/(sqrt(2))^k`)** | `H · T · H` exact integer `l2`-norm `4 == 2^2` (zero float drift) | `+1` limb drift gives `norm=7 != 4` (`rc=82`) | `aqm_hadamard_preserves_norm_doubled`, `aqm_t_gate_preserves_norm`, `neg_ctrl_aqm_drift_and_vram_tamper` |
| **vRAM Codec (`VOMV` 4 KiB)** | Lossless `4,096 B → 148 B` (`27.7×`) sparse strand round-trip (`fnv64=0x726762191301a865`) | Invalid mode tag `9` + 1-bit flip rejected (`rc=84`) | `vram_fill_roundtrip`, `vram_admit_rejects_mismatch`, `neg_ctrl_aqm_drift_and_vram_tamper` |
