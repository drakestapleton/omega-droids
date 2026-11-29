# Canonical Omega Droid Formats (`FORMATS.md`)

Never conflate `.omk` (motif DAG) with `.omds` (general dataset container) or `.omg` (canonical De Bruijn AST stream). Every droid tool, compiler pass, and receipt in the Omega ecosystem uses these eight distinct formats:

| Extension | Magic / Spec | Vocabulary / Header | Purpose & Producer | Tamper / Verification Boundary |
|---|---|---|---|---|
| **`.om`** | Seeded OM-2 text | Human-readable UTF-8 | Authoring & audit viewport for pure Omega source | Compiled by pinned `omega-mv/seed/out/omc` |
| **`.omg`** | `OMGC` | `V=256` De Bruijn AST | Canonical De Bruijn AST token stream (`ollm omg pack/decode/samp`, `O(1)` bitmask) | Strict `V=256` AST grammar |
| **`.omk`** | `OMK01` | `V=1024`, `16 B` header + `4 B`/motif table + 10-bit packed tokens | Hierarchical Re-Pair motif DAG, `basis_hash`-sealed, self-bootstrapped by `omega-helix/tools/omkc/omkc.om` (`pack`/`unpack`/`verify`/`direct`) | `basis_hash` seal + Gate 64 arity/sort soundness |
| **`.omz`** | `OMZ01` | `960..1023` variational tokens | 64 variational generator tokens unfolding 9-token Hamiltonian/Noether specs into `.omk` via 1-pass reverse AD (`524` programs = `2,112 B < 2.19 KB`) | `OmzSymplectic.lean` (`7/7` theorems, totality + Jacobian `det = 1` + Noether `SO(2)`) |
| **`.omh`** | `OMH01` | Goldilocks `F_{p^2}` (`16 B` witness) | `p = 2^64 - 2^32 + 1` extension `F_{p^2}` 16-byte holographic DAG witnesses (`< 1 ns` check) + `O(log T)` Koopman-NTT time-jumper (`T = 10^12`) | `OmhSoundness.lean` (`6/6` theorems, `<= 2^-110` collision bound + `100%` 1-bit tamper refusal) |
| **`.omkp`** | `OMKP` / `OMKP v2` | `24 B` wire header (`flags=0x05` 128-bit $\mathbb{F}_{p^8}$ STARK: `extension_degree=8`, `blowup=8`, `queries=68`, `proven_johnson_bits=102`, `conjectured_soundness_bits=204`) | Droid wire frame over `.omk` (`Gate 62/63/64`, Pi 5 `omega_edge` `:9490`); zero-header RDMA silicon fabric = `omega-helix/tools/omkc/telepathy.om` | `OmkBaseProofs.lean` + `OmkpV2StarkEdge.lean` (`sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: PASS`) |
| **`.omds`** | `OMDS01` | Dataset container | General dataset/trace container (git commits, diffs, JSONL) — **never call `.omds` `.omk`** | Container checksums |
| **`.sp2`** | `OLLMSP02` | `< 30 KB` W4 crystal | Crystallized droid specialist strand (`ollm spcryst`, Spiral-2048 W4) | Cryptographic 1-bit tamper refusal (`rc=61`) |

## Non-English Internal Rule
- **Tier 0 (Deterministic, 0 LLM tokens, `< 5 ms`):** `resir_bot`, `fleetd` patrol, SHA-256 checks, `OMEM01` memo hits, `T-002` wake frames.
- **Tier 1 (Non-English Droid Internals):** Omegese (`T-002`, signed `ocb2:`, `R45`), `.omg`/`.omk`/`.omkp`, and `< 30 KB` `.sp2` crystals on CPU (`omega-llm-15.8m-om2.ck :18098`, `omega-code-v3.ck`). **Never `:18097` TinyStories.**
- **Tier 2 (Human English Boundary Only):** Translate to English only at the outer human boundary (`q36-35b` via `omega-router :18090`).
