# Omega Droids (`omega-droids`)

Canonical front-door repository for **Omega Droids**: science-driven, non-English, Lean-4-verified pure seeded-Omega (`OM-2`) autonomous droids.

## Rules
1. **Call them `droids`, never `bots`** across APIs, UI, CLI, prompts, and docs.
2. **Zero TinyStories:** Never route droids to `:18097` (`hop-omega-chat`, `omega-v2.ck`).
3. **Non-English droid internals:** Droid-to-droid comms and Tier-1 local reasoning stay in Omegese (`T-002` Trinary + signed `ocb2:` 3-digit codebook, `R45`), `.omg` (`OMGC`, `V=256`), `.omk` (`OMK01`, `V=1024`), `.omkp` (`OMKP`, `24 B`), and `< 30 KB` `OLLMSP02` (`.sp2`) crystals. Translate to English only at the outer human boundary (`q36-35b :18090`).
4. **Never conflate `.omk` and `.omds`:** See `docs/FORMATS.md`.
5. **No binary checkpoints in git:** Never commit `.ck`, `.sp`, or `.sp2` files. Publish `.sp2` crystals on Interplane Strand Exchange (`https://interplane.io/strands/`) and commit only text receipts + SHA-256 digests.
6. **Lean 4 base gate:** `docs/proofs/` (`OmkBaseProofs.lean`, `OmzSymplectic.lean`, `OmhSoundness.lean`, `OmkpV2StarkEdge.lean`) must remain `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`), and retain all broken-model negative controls (`negative_controls: PASS`).
7. **License & Notice:** Canonical `Apache-2.0 WITH LLVM-exception` (`LICENSE` SHA-256 `c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2`) + `NOTICE`.
8. **Interplane first, then GitHub:** Land on `spark:git/omega-droids.git` `main` first, then mirror to `github.com/drakestapleton/omega-droids`.
