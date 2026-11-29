# Multi-Host Layer-2 `0x88B5` Telepathy Fabric Soak Receipt (`2026-11-29`)

- **Date:** `2026-11-29`
- **Source:** [`omega-helix/tools/omkc/telepathy_l2.om`](https://github.com/drakestapleton/omega-helix) (Interplane `spark:git/omega-helix.git` commit `f102176`, SHA-256 `d77c11a998bf0d247f8518ba32f628f0835ff37d7c167047ee54cfa802abceba`)
- **Compiler & Binary:** Pure seeded `OM-2` (`omega-mv/seed/out/omc`, zero C, zero `libc`, zero IP/UDP/TCP, zero Linux `rdma_rxe` / `libibverbs`) → **`26,712`-byte** static AArch64 ELF (SHA-256 `c60befb522cb2ce7fd1e103e0336417a6d25e4d2e986a21428b97c14164b7ab0`)
- **Transport Scope:** **`CROSS_HOST_L2_0x88B5_SOAK_PASS`** — raw Ethernet Layer-2 (`EtherType 0x88B5`, 110-byte wire frame, identical layout to bare-metal Aienux `SPARK.EFI` Realtek 8127 MMIO TX/RX ring) across two separate physical AArch64 hosts over physical Ethernet:
  - **Host A:** `spark-b87b` (NVIDIA Grace Cortex-X925 AArch64, `enP7s7`, MAC `4c:bb:47:2b:b8:7b`, `ifindex=2`)
  - **Host B:** `hub` (Raspberry Pi 5 Cortex-A76 AArch64, `eth0`, MAC `2c:cf:67:3f:54:76`, `ifindex=2`)
- **Cryptographic Per-Aperture `rkey` Capability Enforcement:** Every 110-byte L2 frame carries a **128-bit Goldilocks Poseidon2-`E2M1` `{1, 2, 3}` (`sbox = x^7`) capability MAC** bound to `(aperture_secret[rkey_mask], raddr, seq, peer_rkey_mask, arg0, arg1)` with independent keys per verb aperture (`ASK/OFFER` `mask=0x3` vs `BASIS` `mask=0x7`), matching the isolation invariants proved in [`docs/proofs/OmkBaseProofs.lean`](../docs/proofs/OmkBaseProofs.lean) (`sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: PASS`).

---

## 1. Bidirectional Physical Wire Soak Results (`144,000` Raw L2 `0x88B5` Frames)

Each round executes **6 live authenticated Layer-2 wire round-trips (`12` raw Ethernet frames)** across the physical switch:
1. Positive `VERB_OFFER` 64-bit Lattice CAS (descending cost → must win `ST_OK`)
2. Negative `VERB_OFFER` CAS (regressing cost → must reject `ST_CAS_REJECT`)
3. Negative `VERB_OFFER` CAS (unverified `vmask=0` → must reject `ST_CAS_REJECT`)
4. **Negative Control `RKEY_DENY`:** valid `ASK/OFFER` key (`mask=0x3`) attempting `VERB_BASIS` graft → must reject `ST_RKEY_DENY`
5. **Negative Control `CAP_TAG_DENY`:** forged `mask=0x7` with 1-bit flipped 128-bit Poseidon2 capability tag → must reject `ST_CAP_DENY`
6. Positive `VERB_BASIS` 2:4 sparse NVFP4 row graft with valid `BASIS` key (`mask=0x7`) → must succeed `ST_OK` and increment `basis_ver`

| Direction (Client → Blackboard Server) | Rounds | Wire Ops (`×2` Frames) | Elapsed | Avg RTT | Ops/sec | Positive CAS (`ok`) | CAS Rejects (`cas_rej`) | `RKEY_DENY` | `CAP_TAG_DENY` | NVFP4 Graft (`graft_ok`) | Drops |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **Spark (`enP7s7`) → Pi 5 (`eth0`)** | `10,000` | `60,000` (`120,000` frames) | `31.737 s` | `528 µs` | `1,890` | `10,000` | `20,000` | `10,000` | `10,000` | `10,000` | **`0`** |
| **Pi 5 (`eth0`) → Spark (`enP7s7`)** | `2,000` | `12,000` (`24,000` frames) | `6.038 s` | `503 µs` | `1,987` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **Combined Bidirectional Total** | **`12,000`** | **`72,000` (`144,000` frames)** | **`37.775 s`** | **`524 µs`** | **`1,906`** | **`12,000`** | **`24,000`** | **`12,000`** | **`12,000`** | **`12,000`** | **`0`** |

- **Negative-Control Rejection Rate:** **`48,000 / 48,000` (`100.0%`)** across `24,000` CAS regressions/unverified offers, `12,000` unprivileged `rkey` aperture escalations, and `12,000` 1-bit Poseidon2 capability tag forgeries.
- **Exact Selftest Output (both hosts):** `TELEPATHY_L2_SELFTEST: PASS raddr=0x000000100096c800 cap_tag0=0xa7b70302509be275`.

---

## 2. Honest Scope Boundary

- **Verified Today:** Physical 2-host bidirectional Layer-2 `0x88B5` zero-header soak (`144,000` raw Ethernet frames, zero IP/UDP/TCP/Linux-RDMA, 128-bit Poseidon2 cryptographic per-aperture `rkey` isolation) across `spark-b87b` and `hub` (Pi 5).
- **Still `NOT_RUN`:** Bare-metal Aienux `SPARK.EFI` Realtek 8127 MMIO ring soak (zero Linux kernel) and hardware ConnectX-7 RoCEv2 NIC-bypass soak (requires two ConnectX-7-equipped physical hosts).
