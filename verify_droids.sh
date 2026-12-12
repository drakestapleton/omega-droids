#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
cd "$ROOT"

echo "=== Omega Droids Verification Gate ==="

# 1. Verify canonical Apache-2.0 WITH LLVM-exception LICENSE
EXP_LIC="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
GOT_LIC="$(shasum -a 256 LICENSE | awk '{print $1}')"
if [ "$GOT_LIC" != "$EXP_LIC" ]; then
  echo "FAIL: LICENSE sha256 mismatch ($GOT_LIC != $EXP_LIC)" >&2
  exit 1
fi
echo "PASS: LICENSE sha256 verified ($GOT_LIC)"

# 2. Verify required spec, proof, and receipt docs exist
for f in NOTICE README.md AGENTS.md docs/FORMATS.md docs/proofs/README.md receipts/DROID_TRAINING_20261211.md receipts/DROID_TRAINING_WAVE2_20261211.md train/suites/SHA256SUMS.txt; do
  if [ ! -s "$f" ]; then
    echo "FAIL: missing required file $f" >&2
    exit 1
  fi
done
echo "PASS: core specification, proof ledger & 2026-12-11 Wave 1+2 training receipt files present"

# 3. Verify zero binary checkpoints committed to git
if find . -maxdepth 4 \( -name "*.ck" -o -name "*.sp" -o -name "*.sp2" -o -name "*.tok" \) | grep -q .; then
  echo "FAIL: binary checkpoint or tokenized corpus found in repository tree" >&2
  exit 1
fi
echo "PASS: zero binary checkpoints in git tree"

# 4. Verify SHA256SUMS.txt if present
if [ -f receipts/SHA256SUMS.txt ]; then
  shasum -a 256 -c receipts/SHA256SUMS.txt
  echo "PASS: receipts/SHA256SUMS.txt verified"
else
  echo "NOTE: receipts/SHA256SUMS.txt pending Spark Science Council landing"
fi

echo "OMEGA_DROIDS_VERIFY PASS"
