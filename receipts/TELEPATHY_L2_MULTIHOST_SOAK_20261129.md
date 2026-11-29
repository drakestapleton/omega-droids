# 3-Node Unified Telepathy Fabric Soak Receipt (`Spark` + `Pi 5` + `MacBook`, `2026-11-29`)

- **Date:** `2026-11-29`
- **Sources (`omega-helix` Interplane `spark:git/omega-helix.git` commit `ffc927b`):**
  - [`tools/omkc/telepathy_l2.om`](https://github.com/drakestapleton/omega-helix) (SHA-256 `bbab2b649964fee342ee13332a7143032dfff409efad5791f96f0582e3d3bfb6`) → static AArch64 Linux ELF (`5214643c79241471cd3bf4d8e7b8bcd8e139a2b952ed1ccc70fa2a9adc812c70`, compiled via `omega-mv/seed/out/omc`, zero C, zero `libc`, zero Linux `rdma_rxe`)
  - [`tools/omkc/telepathy_mac.om`](https://github.com/drakestapleton/omega-helix) (SHA-256 `6c85b38f51484a32d4936caf6d3adbe3bce845f6f447f3cb892f0844864c23e9`) → native Apple Silicon ARM64 Mach-O (`51,184` bytes, compiled offline via pure-OM Omega NG `@ng a64 macho` + `codesign -s -`, zero C, zero `sudo`)
- **Transport Scope:** **`THREE_NODE_UNIFIED_FABRIC_SOAK_PASS`** — one unified 4 MiB Holographic Law Blackboard (`16,384 × 256 B`) + 64 KiB 2:4 Sparse NVFP4 Basis Matrix shared across all three physical Ethernet hosts using the **exact same 96-byte Telepathy payload** (`raddr`, `seq`, `peer_rkey_mask|flags`, `arg0`, `arg1`, 128-bit Goldilocks Poseidon2-`E2M1` capability MAC, 40-byte payload):
  - **Node 0 (`spark-b87b`):** NVIDIA Grace Cortex-X925 AArch64, `enP7s7` (`4c:bb:47:2b:b8:7b`, `192.168.1.108`), dual-ingress `pollfds` (Raw Layer-2 `0x88B5` + LAN-only UDP `:8850`)
  - **Node 1 (`hub`):** Raspberry Pi 5 Cortex-A76 AArch64, `eth0` (`2c:cf:67:3f:54:76`, `192.168.1.192`), dual-ingress `pollfds` (Raw Layer-2 `0x88B5` + LAN-only UDP `:8850`)
  - **Node 2 (`MacBook`):** Apple Silicon ARM64 Mach-O, `en6` (`AX88179B` Gigabit Ethernet, `6c:1f:f7:cd:f7:bf`, `192.168.1.227`, kernel-pinned via `IP_BOUND_IF=21`, zero `sudo`)
- **Cryptographic Per-Aperture `rkey` Capability Enforcement:** Every frame carries a **128-bit Goldilocks Poseidon2-`E2M1` `{1, 2, 3}` (`sbox = x^7`) capability MAC** with independent keys per verb aperture (`ASK/OFFER` `mask=0x3` vs `BASIS` `mask=0x7`), matching the isolation invariants proved in [`docs/proofs/OmkBaseProofs.lean`](../docs/proofs/OmkBaseProofs.lean) (`sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: PASS`). Bit-exact cross-architecture selftest on all 3 hosts: `raddr=0x000000100096c800 cap_tag0=0xa7b70302509be275`.

---

## 1. Full-Triangle & Simultaneous 3-Node Physical Wire Soak Results (`216,000` Wire Frames)

Each round executes **6 live authenticated wire round-trips (`12` wire frames)**:
1. Positive `VERB_OFFER` 64-bit Lattice CAS (descending cost → `ST_OK`)
2. Negative `VERB_OFFER` CAS (regressing cost → `ST_CAS_REJECT`)
3. Negative `VERB_OFFER` CAS (unverified `vmask=0` → `ST_CAS_REJECT`)
4. **Negative Control `RKEY_DENY`:** valid `ASK/OFFER` key (`mask=0x3`) attempting `VERB_BASIS` graft → `ST_RKEY_DENY`
5. **Negative Control `CAP_TAG_DENY`:** forged `mask=0x7` with 1-bit flipped 128-bit Poseidon2 capability tag → `ST_CAP_DENY`
6. Positive `VERB_BASIS` 2:4 sparse NVFP4 row graft with valid `BASIS` key (`mask=0x7`) → `ST_OK`

| Run / Fabric Edge | Transport | Rounds | Wire Ops (`×2` Frames) | Avg RTT | Ops/sec | `ok` | `cas_rej` | `rkey_deny` | `cap_deny` | `graft_ok` | Drops |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **1a. Spark → Pi 5** | Raw L2 `0x88B5` | `10,000` | `60,000` (`120,000`) | `528 µs` | `1,890` | `10,000` | `20,000` | `10,000` | `10,000` | `10,000` | **`0`** |
| **1b. Pi 5 → Spark** | Raw L2 `0x88B5` | `2,000` | `12,000` (`24,000`) | `503 µs` | `1,987` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **2a. 3-Node Concurrent: Pi 5 → Spark** | Raw L2 `0x88B5` | `2,000` | `12,000` (`24,000`) | `502 µs` | `1,988` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **2b. 3-Node Concurrent: MacBook → Spark** *(simultaneous with 2a on same Spark blackboard)* | `en6` `IP_BOUND_IF=21` UDP `:8850` | `2,000` | `12,000` (`24,000`) | **`436 µs`** | **`2,293`** | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **3. Direct MacBook → Pi 5** | `en6` `IP_BOUND_IF=21` UDP `:8850` | `2,000` | `12,000` (`24,000`) | **`478 µs`** | **`2,089`** | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **Combined 3-Node Unified Fabric Total** | **L2 `0x88B5` + `en6` `:8850`** | **`18,000`** | **`108,000` (`216,000` frames)** | **`436–528 µs`** | **`1,890–2,293`** | **`18,000`** | **`36,000`** | **`18,000`** | **`18,000`** | **`18,000`** | **`0`** |

- **Spark Concurrent Unified Fabric Server Summary (Run 2a + 2b):** `TELEPATHY_FABRIC_DONE frames=24000 l2_frames=12000 udp_frames=12000 ok=4000 cas_rej=8000 rkey_deny=4000 cap_deny=4000 graft_ok=4000`.
- **Negative-Control Rejection Rate:** **`72,000 / 72,000` (`100.0%`)** across `36,000` CAS regressions/unverified offers, `18,000` unprivileged `rkey` aperture escalations, and `18,000` 1-bit Poseidon2 capability tag forgeries.

---

## 2. Honest Scope Boundary

- **Verified Today:** Full 3-node physical Ethernet triangle (`Spark` + `Pi 5` + `MacBook`) + simultaneous multi-node convergence onto a single unified 4 MiB Holographic Law Blackboard (`216,000` wire frames, `0` drops, `100%` 128-bit Poseidon2 capability MAC & `rkey` enforcement, zero `sudo` on MacBook).
- **Still `NOT_RUN`:** Bare-metal Aienux `SPARK.EFI` Realtek 8127 MMIO ring soak (zero Linux kernel) and hardware ConnectX-7 RoCEv2 NIC-bypass soak (requires two ConnectX-7-equipped physical hosts).
