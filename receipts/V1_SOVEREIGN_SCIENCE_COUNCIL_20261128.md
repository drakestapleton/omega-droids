# `omega-helix` `v1.0.0` Sovereign Science Council & `OMKP v2` STARK Closure Receipt (`2026-11-28`)

- **Companion Repository:** [`omega-helix`](https://github.com/drakestapleton/omega-helix) — release tag `v1.0.0` (`4f8a4c5`, Milestone `M3`: Sovereign `OLLMSP02` W4 Science Council closure & permanent substrate freeze), following `v0.4.2` (`ef82307`) and `v0.5.0` (`e9ce0b0`, Milestone `M2`), with `omrun` Refinery-wired disposable runner at `de60059`.
- **Public GET-Only Receipt URL:** https://interplane.io/evidence/omega-helix-v1.0.0.json (`HTTP 200`, SHA-256 `37b0546e35131ec3134ddb48d12e4d88097307311b1da4520fcb6e86fe239649`)
- **Pinned Basis Hash:** `0x949e18774e11f38e` (canonical Rung-4 Slots `768..783`)
- **Compiler:** Pure seeded `OM-2` (`omc`, zero C, zero `libc`, zero CUDA, zero `nvidia.ko`, zero custom `.ko`)
- **Hardware Scope:**
  - **Host / GPU:** `spark-b87b` (`192.168.1.108`, Linux `7.0.0-1019-nvidia` with one-shot ACPI IORT override `direct-relaxable`, NVIDIA GB10 / `GB20B` `10de:2e12` at `000f:01:00.0`, 48 SMs, ARM SMMUv3 IOMMU group `20`)
  - **Edge Verifier:** Raspberry Pi 5 (`192.168.1.192:9490`, Cortex-A76 AArch64, LAN-only UFW `9490/tcp ALLOW 192.168.1.0/24`)
- **GPU Telemetry & Verdicts:**
  - `verdict: FULL_WORKLOAD_GPU_PASS` (`workload_kind=gemm`, `gemm_shape=16x8x128`, `ctas=48`, `warps=384`, `payload_bytes=76500992`, `936.30 TFLOP/s` FP4 sparse tensor)
  - `microkernel_probe_verdict: MICROKERNEL_SASS_PASS` (`M16` `marker=0x16c0ffee`, `neg_ctrl=0`, `fault_st=0`)
  - `XID_DELTA=0` (`XID0=0`, `XID1=0`, fail-closed `sudo -n dmesg`)
  - `DMESG_FAULTS=0`

---

## 1. Crystallized `OLLMSP02` W4 Science Council Strands (`3 × 3,664` bytes)

All three Science Council specialist strands were crystallized via pure-OM-2 `spcryst` (`d=32`, `bits=4`, exact `3,664` bytes per strand), evaluated with `spweval`, deterministically sampled (`seed=42`) with `spsamp`, and checked against 1-bit tamper (`tamper.sp2` → `rc=61`).

| Strand Role | Strand Size | `spweval` Loss (Base → Strand) | Strand SHA-256 | Output `.omk` SHA-256 |
| :--- | :--- | :--- | :--- | :--- |
| `sci_physics` | `3,664` bytes | `9010734 → 6992486` | `dd3e5f26afbd03c77cd79ca981cd20a11c0599a534e31649564444ce45812009` | `0b29bdef00d07e2779ee88ded016115ab275cf554e7384753c305f53882c44e4` |
| `sci_math` | `3,664` bytes | `8624841 → 6817577` | `6e150abde64e83f6270b95dc8b6c888af15fe138d09ab72880c8e2c9263b9dc7` | `e6a5c0dd5f33966b239f9d708c8fa76bce58b31fac40f5e9333497fb502ed212` |
| `sci_verify` | `3,664` bytes | `9497479 → 7497524` | `2e224475b7c2cb3d95d1087b00ee72fecdddf9f845a91af1eebdfeb4bc9f2fca` | `2638046d846f1fda2bdf2434532fe6bb5d6be42a7f20feda68da2396e65996da` |

- **1-Bit Tamper Negative Control:** `tamper.sp2` rejected fail-closed with `rc=61`.

---

## 2. Workload-Bound `OMKP v2` 128-Bit $\mathbb{F}_{p^8}$ STARK → Pi 5 `:9490`

- **ZK-STARK Soundness Floor (2026-11-28 Audit Standard):**
  - Base field: Goldilocks $p = 2^{64} - 2^{32} + 1$; `extension_degree = 8` ($\mathbb{F}_{p^8}$); `blowup = 8`; `queries = 68`; `proven_johnson_bits = 102` ($\ge 100$); `conjectured_soundness_bits = 204` ($\ge 128$); `0` raw trace bytes transmitted.
- **Canonical Workload Commitments:**
  - `W_DIGEST`: `917d50bb3bd771ea464fb431b81994915c71ebcf1d787ffa15c7f2bc661cb6a9`
  - `OUT_DIGEST`: `64fd915cec76e17dfdc90c53527e0ac58034eab0bd2b5f3563f298845a56473d`
  - `GPU_COMMIT`: `6b2849ef4df05acb08b7bac0ec96d12ac5d81d43edb15c064441708bcfad8287`
  - `MASTER_COMMIT`: `a2b88054f8db29fe61eb6c4d14e4a9060a39e4e81c28438ff04805e39fc72278`
- **Spark Prover (`omkp_v2_prover_m3`, `25,584`-byte static AArch64 ELF):** `OMKP_V2_PROVER PASS bytes=100381 queries=68 proven_bits=102 conj_bits=204 root0=0xc55742edb42f7469` (`flags=0x05`, `10 ms` wall-clock).
- **Live Pi 5 Verification (`192.168.1.192:9490/omkp`):**
  - Honest `OMKP v2` STARK (`flags=0x05`, `100,381` bytes): `HTTP 200` (`code:0, sealed:1, accepted:4`, `61.90 ms`)
  - **5/5 Negative Controls Rejected (`HTTP 403`):**
    - `NC1` weight/seed claim `a0` 1-bit tamper → `HTTP 403` (`code:85`)
    - `NC2` output/GPU claim `a1` 1-bit tamper → `HTTP 403` (`code:85`)
    - `NC3` header `msg_id` 1-bit tamper → `HTTP 403` (`code:85`)
    - `NC4` high-degree FRI forge (`c_final + 1`) → `HTTP 403` (`code:86`)
    - `NC5` AIR quotient forge (`Q[i] + 1`) → `HTTP 403` (`code:87`)

---

## 3. Lean 4 Formal Verification (`docs/proofs/OmkpV2StarkEdge.lean`)

- **Toolchain:** `leanprover/lean4:v4.36.0` on DGX Spark
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]`
- `broken_model_controls: 3/3` (`negative_controls: PASS` — `neg_ctrl_v2_gates_85_86_87`: Gate 85 Merkle/header, Gate 86 FRI colinearity, Gate 87 AIR quotient all map to `HTTP 403`)
- **Theorems (`5/5 PASS`):** `omkp_v2_packet_fits_128k`, `fri_eval_domain_colinearity_exact`, `air_transition_quotient_sound`, `omkp_v2_128bit_soundness`, `neg_ctrl_v2_gates_85_86_87`.
- **SHA-256 (`docs/proofs/OmkpV2StarkEdge.lean`):** `32cbbdf88251a7f0e893c117db67d2e769300d38dcab67ad0785277e3627b629`
