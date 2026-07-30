#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/tests/helpers.sh"

tmpdir="$(mktemp -d)"
export HOME="$tmpdir"
unset BUN_INSTALL DENO_INSTALL COURSIER_BIN
mkdir -p "$HOME/.local/bin" "$HOME/go/bin" "$HOME/.bun/bin" "$HOME/.deno/bin" "$HOME/.lmstudio/bin"
mkdir -p "$HOME/Library/Application Support/Coursier/bin"
mkdir -p "$HOME/platform-tools"

export BASH_PRELUDE_DEBUG=0
# shellcheck source=/dev/null
source "$ROOT/environment"
# shellcheck source=/dev/null
source "$ROOT/tools/path-local"
# shellcheck source=/dev/null
source "$ROOT/tools/go"
# shellcheck source=/dev/null
source "$ROOT/tools/bun"
# shellcheck source=/dev/null
source "$ROOT/tools/deno"
# shellcheck source=/dev/null
source "$ROOT/tools/lmstudio"
# shellcheck source=/dev/null
source "$ROOT/tools/coursier"
# shellcheck source=/dev/null
source "$ROOT/tools/android"
# shellcheck source=/dev/null
source "$ROOT/tools/locale"

assert_contains "$PATH" "$HOME/.local/bin" "path-local"
assert_contains "$PATH" "$HOME/go/bin" "go"
assert_contains "$PATH" "$HOME/.bun/bin" "bun"
assert_contains "$PATH" "$HOME/.deno/bin" "deno"
assert_contains "$PATH" "$HOME/.lmstudio/bin" "lmstudio"
assert_contains "$PATH" "$HOME/Library/Application Support/Coursier/bin" "coursier"
assert_contains "$PATH" "$HOME/platform-tools" "android"
assert_eq "${LANG}" "en_US.UTF-8" "locale LANG"
assert_eq "${LC_CTYPE}" "en_US.UTF-8" "locale LC_CTYPE"
pass "path tools with fake HOME"

# missing dir should not error
rm -rf "$HOME/go"
export BASH_PRELUDE_DEBUG=1
set +e
out="$(
  # shellcheck source=/dev/null
  source "$ROOT/tools/go" 2>&1
)"
rc=$?
set -e
assert_eq "$rc" "0" "go missing does not abort"
# sourced function return may be 0 from outer; ensure no abort and debug mentions skip
assert_contains "$out" "bash-prelude:" "go missing debug"
pass "go missing degrades"

rm -rf "$tmpdir"
echo "All path tool tests passed."
