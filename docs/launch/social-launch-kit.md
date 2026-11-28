# Omega Droids — Public Launch Distribution Kit

> **Pre-Post Check:** Replace every `[SCIENCE_COUNCIL_SHA256_PENDING]` marker with the exact landed Spark receipt hash before posting. Zero hype words, zero trackers, every claim tied to a verifiable file.

---

## 1. X / Twitter Launch Thread (6 Posts)

### Post 1 (Attach: `omega-droids-hero.jpg`)
We are launching **Omega Droids**.

Not bots. Not agents.

Science-driven workers in `< 30 KB` crystallized strands that think in non-English AST/motif wire (`.omg` / `.omk` / `.omkp`), prove their own safety boundaries in **Lean 4**, and run on hardware you own.

Zero login. Zero cloud API. Zero trackers.
https://www.aienos.com/droids/

### Post 2 (Attach: `omega-droids-architecture.jpg`)
Why kill "bots" and "agents"?

Because today's "agents" burn cloud tokens passing bloated English JSON to themselves behind prompt guardrails that break on the first edge case.

Omega Droids invert the whole stack:
- **Tier 0 (`< 5 ms`, 0 LLM tokens):** Deterministic pure-Omega audits & SHA-256 checks
- **Tier 1 (Non-English):** Omegese (`T-002` / `ocb2:`), `.omg` ASTs, `.omk` motif DAGs, `< 30 KB` `.sp2` crystals
- **Tier 2 (Human boundary only):** English prose only at the outer door

### Post 3 (Lean 4 Base)
Before a single byte moves, the droid base is kernel-verified in **Lean 4** (`leanprover/lean4:v4.35.0`, `OmkBaseProofs.lean`):
- **13 / 13 theorems proved**
- `sorry_count: 0`, `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`)
- 4 broken-model negative controls refuted (overprivileged masks, buggy CAS, unclosed `OMMA`, and cross-sort injection).

### Post 4 (The 3-Droid Science Council)
First specialists out of the gate: the **3-Droid Science Council** trained & crystallized on DGX Spark (`omega-helix` `9e42e31`, `1,025` `omc`-verified pure `.om` scientific programs, **30/30 (100%) `omc` compile rate**):
- `sci_physics` — `3,664 B` `.sp2` (`3cd33ae7...4d785a23`), `37.9x` `.omg->.omk`, `0.2377` BPB, `10/10` compile
- `sci_math` — `3,664 B` `.sp2` (`93566533...751c2133`), `37.2x` `.omg->.omk`, `0.2171` BPB, `10/10` compile
- `sci_verify` — `3,664 B` `.sp2` (`86100527...5033b1b1`), `27.3x` `.omg->.omk`, `0.2823` BPB, `10/10` compile

All 3 pass 1-bit tamper refusal (`exit 61`) & `OMKP` firewall.
Strands: https://interplane.io/strands/

### Post 5 (Format Consolidation & Silicon Receipts)
We consolidated the entire droid format stack into 6 clean layers (`docs/FORMATS.md`):
- `.om` (source viewport)
- `.omg` (`OMGC`, `V=256` De Bruijn AST)
- `.omk` (`OMK01`, `V=1024` Re-Pair motif DAG)
- `.omkp` (`OMKP`, `24 B` wire / `telepathy.om`)
- `.omds` (`OMDS01` datasets — never conflated with `.omk`)
- `.sp2` (`OLLMSP02` `< 30 KB` W4 crystal)

Backed by `omega-fleet` (`0.938 ms` Landlock+seccomp `execpure`, `3.65 us` `OMEGA-MEMO`, `3.11 ms` 3-of-4 BFT quorum).

### Post 6 (Verify It Yourself + Honest Limits)
Nothing is for sale. Open DevTools -> Network on https://www.aienos.com/droids/ and verify zero third-party requests and zero cookies.

Clone & check locally (Apache-2.0 WITH LLVM-exception):
`git clone https://interplane.io/drakestapleton/omega-droids.git`

And read what is still `NOT RUN` (physical multi-node RDMA soak) right beside what is verified today.

---

## 2. Show HN Post Draft

**Title:** `Show HN: Omega Droids – <30 KB non-English science droids with a Lean 4 verified base`
**URL:** `https://www.aienos.com/droids/`

**First Comment (Author Note):**
Hi HN — I built Omega Droids because I got tired of "AI agents" that are really Python wrappers burning cloud tokens to pass English JSON to themselves behind prompt-only guardrails.

Omega Droids are pure seeded-Omega (`.om`) autonomous workers with three concrete differences:
1. **Non-English internals:** Droid-to-droid coordination and Tier-1 local reasoning use Omegese (`T-002` / `ocb2:`), `.omg` (`V=256` De Bruijn AST streams), `.omk` (`V=1024` hierarchical Re-Pair motif DAGs), and `< 30 KB` W4 `OLLMSP02` (`.sp2`) crystallized strands (with 1-bit tamper refusal `rc=61`). English is used only at the outer human boundary.
2. **Lean 4 kernel-verified base (`OmkBaseProofs.lean`):** 13/13 theorems verified on `leanprover/lean4:v4.35.0` (`sorry_count=0`, `native_decide_count=0`, standard axioms only) covering zero-header `raddrEncode` injectivity (`telepathy.om`), hardware `rkey`/`SMMUv3` aperture isolation, 64-bit Lattice CAS cost monotonicity, Gate 64 motif/sort soundness, plus 4 broken-model negative controls that intentionally break isolation/CAS/Gate 64 to prove the checker rejects bad models.
3. **3-Droid Science Council (`sci_physics`, `sci_math`, `sci_verify`):** Trained on `1,025` `omc`-verified pure `.om` scientific programs on DGX Spark (`omega-helix` `9e42e31`): **`30/30` (`100%`) `omc` compile validity**, each crystallized into a **`3,664 B` (`3.6 KB`)** `OLLMSP02` (`.sp2`) strand (`3cd33ae7...`, `93566533...`, `86100527...`), all passing 1-bit tamper refusal (`exit 61`) and `OMKP` firewall checks — backed by `omega-fleet` (`0.938 ms` Landlock+seccomp `execpure` sandbox, `3.65 us` SHA-256 `OMEGA-MEMO` hits, `3.11 ms` 3-of-4 BFT quorum).

What is NOT run yet (listed in plain sight on the page): physical multi-node RDMA soak of `telepathy.om` across separate physical hosts is `NOT RUN` (host/Spark + Lean 4 verified only).

Everything is Apache-2.0 WITH LLVM-exception, zero login, zero cookies, zero trackers (check DevTools -> Network).
Repo: https://interplane.io/drakestapleton/omega-droids
Happy to answer questions about the Lean 4 proofs, the `.omk` motif format, or `execpure` sandboxing!
