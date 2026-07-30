# AGENTS.md

Guidance for humans and coding agents working in this bash prelude repo.

## What this repo is

Portable bash config for Mac and Linux. Clone it, `source ~/.prelude/entry` from `~/.bashrc`, and enable/disable modules per machine by commenting or uncommenting `source` lines in `entry`.

Missing tools must not break shell startup. Use the shared helpers so modules degrade quietly (or log when `BASH_PRELUDE_DEBUG=1`).

## Layout

```
entry                 # Load order + per-machine enable/disable (comment source lines)
environment           # OS flags + prelude_require_tool / prelude_require_file
prompt                # PS1 and related prompt/env cosmetics
aliases               # Aliases, functions, commented historical stubs
tools/<name>          # One file per tool (init, PATH, completions)
tests/                # Bash smoke/unit scripts
docs/superpowers/     # Design specs and implementation plans
```

Load order is always:

1. `entry` sets `BASH_PRELUDE_ROOT` and `BASH_PRELUDE_DEBUG`
2. `environment` (helpers + OS detection)
3. `prompt`, then `aliases`
4. Each enabled `tools/*` via absolute `"$BASH_PRELUDE_ROOT/tools/..."` paths

Never use `source ./relative` from `entry` — cwd is not the repo.

## Tool modules (`tools/`)

Each third-party or install-specific concern lives in **one** file under `tools/`. Completions for that tool belong in the **same** file (no separate `completions/` tree).

### Required header

Every `tools/<name>` file starts with a shebang and a documentation block:

```bash
#!/usr/bin/env bash
#
# <Tool name> — one-line purpose.
# Website: https://example.com
# Repo:    https://github.com/org/repo
#
```

Use `Docs:` / `Spec:` instead of `Repo:` when there is no public source repo. Keep links accurate and useful for future maintainers.

### Required gate before real logic

After the header, the **first executable logic** must be a guard. Do not mutate `PATH`, `eval`, `source` vendor scripts, or register completions before the gate succeeds.

Prefer the shared helpers from `environment`:

```bash
# Binary on PATH
prelude_require_tool <name> [binary] || return 0

# Required file or directory exists ([ -e ])
prelude_require_file <name> <path> || return 0
```

Patterns:

| Kind | Guard |
|------|--------|
| CLI with completion (ngrok, kubectl, talos) | `prelude_require_tool` then completions |
| Vendor env script (cargo, ghcup, fzf, orbstack, opam, nvm) | `prelude_require_file` on the script, then source it |
| PATH append (bun, deno, go, android, lmstudio, …) | `prelude_require_file` on the install/bin dir, then `export PATH=...` |
| Pure env with nothing to install (`locale`) | No require helper; export only |

On success, `prelude_require_tool` sets and exports `PRELUDE_TOOL_BIN` and `PRELUDE_TOOL_PREFIX`. Resolve config defaults under `$HOME` (allow override if already set). Use portable `$HOME` paths — never hardcode `/Users/<name>/...`.

When skipping, helpers return non-zero and optionally print `bash-prelude: ...` to stderr if `BASH_PRELUDE_DEBUG=1`. Callers always `|| return 0` so a sourced module exits cleanly.

### Enable / disable

`entry` lists every tool with an explicit `source` line. Per machine:

- **Enable:** uncomment the line
- **Disable:** comment the line

Do not auto-glob `tools/*`. Presence of a file does not load it until `entry` sources it.

## Workflows

### Adding a new tool

1. Create `tools/<name>` with:
   - shebang
   - documentation header (purpose + website + repo/docs)
   - gate via `prelude_require_tool` and/or `prelude_require_file`
   - then PATH / init / completions only
2. Add a `source "$BASH_PRELUDE_ROOT/tools/<name>"` line to `entry` (place it near related tools; keep locale/brew early if order matters).
3. Prefer `$HOME`-relative defaults; guard optional overrides with `: "${VAR:=default}"`.
4. Add or extend a test under `tests/` if the module has non-trivial behavior (especially guards and PATH effects).
5. Run shellcheck (`shellcheck -s bash tools/<name> entry …`) and the relevant `tests/test_*.sh` scripts.
6. Commit the new tool file + `entry` (+ tests) together.

### Editing a tool

1. Keep the documentation header up to date (links, purpose).
2. Do not move completions into a separate tree — edit the same `tools/<name>` file.
3. Preserve the gate-first contract: any new `eval`/`source`/`PATH` change stays **after** the require helper.
4. If the binary name differs from the module name (e.g. talos → `talosctl`), use `prelude_require_tool <name> <binary>`.
5. Re-run tests and shellcheck for touched files.
6. Leave obsolete snippets as **commented stubs** in the same file (or `aliases`) rather than deleting history the user may want later — unless the user asks to remove them.

### Deleting a tool

1. Remove the `source .../tools/<name>` line from `entry` (or comment it if temporarily disabled — full delete means remove the line).
2. Delete `tools/<name>`.
3. Remove or update tests that reference that module.
4. Grep the repo for the tool name (`aliases`, README, docs) and clean leftovers.
5. Run the test suite to confirm `entry` still sources cleanly.

## Shared helpers (do not reinvent)

Defined in `environment`:

- `prelude_require_tool name [binary]` — `command -v` guard; sets `PRELUDE_TOOL_BIN` / `PRELUDE_TOOL_PREFIX`
- `prelude_require_file name path` — `[ -e path ]` guard (files **or** directories)

Prefer `command -v` over `which`. Debug messages use the `bash-prelude:` prefix on stderr.

## Aliases and prompt

- Shell aliases/functions that are not tied to a single tool install go in `aliases`.
- Prompt / `PS1` / `CLICOLOR` / `LSCOLORS` go in `prompt`.
- `alias-edit` / `alias-reload` should target prelude paths (`$BASH_PRELUDE_ROOT`), not `~/.bashrc`.

## Testing and lint

```bash
bash tests/test_require.sh
bash tests/test_entry_smoke.sh
bash tests/test_tools_path.sh
bash tests/test_tools_fileinit.sh
bash tests/test_tools_cli.sh
shellcheck -s bash entry environment prompt aliases tools/* tests/*.sh
```

## Out of scope for agents

- Installing the underlying tools (brew, nvm, etc.) on the host
- Auto-enabling modules based on detection (guards degrade; `entry` still controls load)
- Pushing to remote unless the user explicitly asks
