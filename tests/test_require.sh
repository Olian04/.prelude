#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/tests/helpers.sh"

# environment is not fully implemented yet — this should fail until Task 1 Step 4
# shellcheck source=/dev/null
source "$ROOT/environment"

# missing tool, quiet
export BASH_PRELUDE_DEBUG=0
set +e
out="$(prelude_require_tool definitely-missing-tool-xyz 2>&1)"
rc=$?
set -e
assert_eq "$rc" "1" "missing tool returns 1"
assert_eq "$out" "" "missing tool is quiet when debug=0"
pass "missing tool quiet"

# missing tool, debug
export BASH_PRELUDE_DEBUG=1
set +e
out="$(prelude_require_tool definitely-missing-tool-xyz 2>&1)"
rc=$?
set -e
assert_eq "$rc" "1" "missing tool returns 1 with debug"
assert_contains "$out" "bash-prelude:" "debug prefix"
assert_contains "$out" "definitely-missing-tool-xyz" "debug names tool"
pass "missing tool debug"

# present tool (bash itself)
export BASH_PRELUDE_DEBUG=0
prelude_require_tool bash || { echo "FAIL: bash should be found"; exit 1; }
[[ -n "${PRELUDE_TOOL_BIN:-}" ]] || { echo "FAIL: PRELUDE_TOOL_BIN unset"; exit 1; }
[[ -n "${PRELUDE_TOOL_PREFIX:-}" ]] || { echo "FAIL: PRELUDE_TOOL_PREFIX unset"; exit 1; }
pass "present tool sets bin/prefix"

# missing file
tmpdir="$(mktemp -d)"
export BASH_PRELUDE_DEBUG=0
set +e
out="$(prelude_require_file sample "$tmpdir/nope" 2>&1)"
rc=$?
set -e
assert_eq "$rc" "1" "missing file returns 1"
assert_eq "$out" "" "missing file quiet"
pass "missing file quiet"

# existing directory (PATH-style modules)
export BASH_PRELUDE_DEBUG=0
prelude_require_file sampledir "$tmpdir" || { echo "FAIL: dir should pass -e"; exit 1; }
pass "existing dir via require_file"

# existing file
touch "$tmpdir/f"
prelude_require_file samplefile "$tmpdir/f" || { echo "FAIL: file should pass"; exit 1; }
pass "existing file via require_file"

rm -rf "$tmpdir"
echo "All helper tests passed."
