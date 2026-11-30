---
date: 2026-11-29
scope: CPU-only (DGX Spark Grace AArch64 + MacBook Apple Silicon ARM64)
gpu_scope: NOT_RUN
omega_fleet_commit: 6bd4402
omega_principia_doi: "10.5281/zenodo.24665682"
---

# Live `OMTR01` Production Tracing & 10th `OLLMSP02` Crystal (`droid_omega_trace.sp2`)

## 1. 10th `OLLMSP02` W4 Specialist Strand (`droid_omega_trace.sp2`)

Crystallized on DGX Spark CPU (`nice -n 10`, zero GPU wake, `GPU: NOT_RUN`) from pure seeded `OM-2` `omega_trace.om` + `omsci_omega_trace.om` (`37,919` bytes -> `17,363` BPE tokens via `omega4096.bin`) over `omega-llm-15.8m-om2.ck` (`OLLMCK03`, `V=4096`, `D=384`):

| Field | Measured Value |
|---|---|
| Strand Path | `~/.local/share/omega-droids/strands/droid_omega_trace.sp2` |
| Binary Size & Magic | `18,512` bytes (`18.08 KB`), header `OLLMSP02` |
| Strand SHA-256 | `35e0b53407c04a997c43ed6fb841f8de61496e05aa13e04d8f10b6d116a078e2` |
| `ollm spcryst` Calibration Loss | `SPCRYST 8 384 64 1 4 1024 4167935 3143807 18432 19203` (`4.168 -> 3.144`, `19.20 s` CPU) |
| `ollm spweval` Held-Out Loss | `SPWEVAL 1 1 8 3566807 2937306 4237637` (`3.567 -> 2.937` reduction) |
| 1-Bit Tamper Negative Control | `TAMPER_RC=61` (exact fail-closed refusal on 1-bit flip) |
| Active `.sp2` Strands on Spark | `10` verified `OLLMSP02` strands (`strands_sp2=10`) |

## 2. Live `OMTR01` Production Tracing in `omega-fleet` (`6bd4402`)

`fleetd` (`:18500`, `omega-fleet.service` active) now records real live causal `(hop_a -> hop_b)` pairs into a 512-record `OMTR01` ring across `fleet_dispatch_req`, `dp_run_patrol_cycle`, `mr_run_cycle`, and `wt_run_req`, serving raw signed binary `OMTR01` at `GET /api/v1/trace/live.omtr` and piping `/tmp/omega-fleet-state/live.omtr` directly into `./bin/omega-trace` on `POST /api/v1/droids/trace-audit`.

- **Gates:** `FLEET-GATE PASS`, `OMEGA-TRACE SELF-TEST PASS (8/8)`, `FLEET-MAC CHECK PASS`
- **Live Pipe (`curl -fsS http://127.0.0.1:18500/api/v1/trace/live.omtr | ~/.local/bin/omega-trace`):**
  - `912` bytes (`24 B` header + `36 * 24 B` records + `24 B` `OMTRED` MAC trailer)
  - `PIPE=OK records=36 joined=18 drops=0`
  - `CODEC vis=141 packed=1 coupled_bytes=10 local16_shuf_bytes=10 blowup_permille=0`
  - `VERDICT=SHARED_LOAD_SPIKE CAUSE=A->B`
  - `MDC_COUNT=0`
  - `HALL_BOTTLENECK=NONE`
- **Live `POST /api/v1/droids/trace-audit`:**
  - `mrmoe.strands_sp2=10`, `mrmoe.cert_18098_up=1`, `mrmoe.trace_audits=1`, `mrmoe.trace_records=36`
  - `AEGIS-4` trace populated with live `omega-trace` stdout and SHA-256 receipt `30561e5e721206d2eee893558ca21670e23e972365f41f1e23b7df9f4abc0055`.
- **Interactive Browser GUI Clicks:** `NOT_RUN` (verified via live HTTP/JSON and binary `OMTR01` pipe).
