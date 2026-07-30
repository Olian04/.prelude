#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/tests/helpers.sh"
# shellcheck source=/dev/null
source "$ROOT/environment"

tmpdir="$(mktemp -d)"
export HOME="$tmpdir"

# cargo env stub
mkdir -p "$HOME/.cargo"
cat >"$HOME/.cargo/env" <<'EOF'
export CARGO_PRELUDE_TEST=1
EOF

export BASH_PRELUDE_DEBUG=0
# shellcheck source=/dev/null
source "$ROOT/tools/cargo"
assert_eq "${CARGO_PRELUDE_TEST:-}" "1" "cargo env sourced"
pass "cargo"

# missing ghcup quiet
set +e
out="$(
  # shellcheck source=/dev/null
  source "$ROOT/tools/ghcup" 2>&1
)"
set -e
assert_eq "$out" "" "ghcup quiet when missing"
pass "ghcup missing"

# nvm missing quiet with debug off
set +e
out="$(
  # shellcheck source=/dev/null
  source "$ROOT/tools/nvm" 2>&1
)"
set -e
assert_eq "$out" "" "nvm quiet when missing"
pass "nvm missing"

rm -rf "$tmpdir"
echo "All file-init tool tests passed."
