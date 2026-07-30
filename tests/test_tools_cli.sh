#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/tests/helpers.sh"
# shellcheck source=/dev/null
source "$ROOT/environment"

# ngrok/talos missing should be quiet
empty_path="$(mktemp -d)"
trap 'rm -rf "$empty_path"' EXIT
set +e
out="$(
  PATH="$empty_path"
  export BASH_PRELUDE_DEBUG=0
  # shellcheck source=/dev/null
  source "$ROOT/tools/ngrok" 2>&1
  # shellcheck source=/dev/null
  source "$ROOT/tools/talos" 2>&1
)"
set -e
assert_eq "$out" "" "ngrok/talos quiet when missing"
pass "ngrok/talos missing"

# bash-completion module should not abort on mac without system paths
set +e
out="$(
  # shellcheck source=/dev/null
  source "$ROOT/tools/bash-completion" 2>&1
)"
rc=$?
set -e
assert_eq "$rc" "0" "bash-completion sources"
pass "bash-completion"

echo "All cli tool tests passed."
