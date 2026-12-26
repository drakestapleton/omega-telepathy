#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
cd "$ROOT"

echo "=== Omega Telepathy Verification Gate ==="

# 1. Verify canonical MIT LICENSE
EXP_LIC="610fb442aefb71c9272d5b4b2cf484107e033c31d0c9fb7607cb2ec59e97f6cb"
GOT_LIC="$(shasum -a 256 LICENSE | awk '{print $1}')"
if [ "$GOT_LIC" != "$EXP_LIC" ]; then
  echo "FAIL: LICENSE sha256 mismatch ($GOT_LIC != $EXP_LIC)" >&2
  exit 1
fi
echo "PASS: LICENSE sha256 verified ($GOT_LIC)"

# 2. Verify zero C/C++ sources or binary checkpoints in git tree
if find . -maxdepth 3 \( -name "*.c" -o -name "*.h" -o -name "*.ck" -o -name "*.sp" -o -name "*.sp2" \) | grep -q .; then
  echo "FAIL: banned C/header or binary checkpoint found in repository tree" >&2
  exit 1
fi
echo "PASS: zero C/headers and zero binary checkpoints in git tree"

# 3. Verify SHA256SUMS.txt
shasum -a 256 -c receipts/SHA256SUMS.txt
echo "PASS: receipts/SHA256SUMS.txt verified"

echo "OMEGA_TELEPATHY_VERIFY PASS"
