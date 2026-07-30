#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/tests/helpers.sh"

set +e
BASH_PRELUDE_DEBUG=0 bash -c "source '$ROOT/entry'" >/dev/null 2>&1
rc=$?
set -e
assert_eq "$rc" "0" "entry sources cleanly"
pass "entry smoke"

# Probe exports, prompt, and aliases without sourcing entry into this strict-mode shell.
eval "$(
  BASH_PRELUDE_DEBUG=0 bash -c "
    source '$ROOT/entry' >/dev/null 2>&1 || exit 1
    printf 'SMOKE_DEBUG=%q\n' \"\${BASH_PRELUDE_DEBUG}\"
    printf 'SMOKE_ROOT=%q\n' \"\${BASH_PRELUDE_ROOT}\"
    printf 'SMOKE_PS1=%q\n' \"\${PS1-}\"
    alias k >/dev/null 2>&1 && echo SMOKE_ALIAS_K=1 || echo SMOKE_ALIAS_K=0
  "
)"
assert_eq "${SMOKE_DEBUG}" "0" "debug defaults to 0"
[[ -n "${SMOKE_ROOT:-}" ]] || { echo "FAIL: BASH_PRELUDE_ROOT unset"; exit 1; }
assert_eq "$SMOKE_ROOT" "$ROOT" "root matches repo"
pass "entry exports"

[[ -n "${SMOKE_PS1:-}" ]] || { echo "FAIL: PS1 unset"; exit 1; }
assert_eq "${SMOKE_ALIAS_K}" "1" "alias k present"
pass "prompt and aliases loaded"

echo "All entry smoke tests passed."
