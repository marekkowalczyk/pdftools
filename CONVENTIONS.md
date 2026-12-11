# pdftools Conventions

Standards for behavior and CLI design across all tools in the suite. When building or modifying a tool, treat these as requirements, not suggestions.

## Error output

- All errors and warnings go to **stderr**.
- Prefix every error/warning with the tool name: `toolname: message`.
- Exit code **reflects failure**: exit 1 if any file fails, even if others succeed.

## Output verbosity

- **Rule of Silence.** Success is not news. Tools are silent by default — including on files where something happened (compressed, converted, stamped…). Never print progress headers or "nothing to do" messages.
- `--verbose` / `-v` opts into per-file reporting of what happened.
- `--quiet` / `-q` suppresses all non-error stdout, including `--verbose` and `--dry-run` output — it always wins.
- A `--dry-run` / `-n` flag is appropriate for any tool that modifies files in-place. Because its only purpose is to report what would happen, its preview output is shown by default (not gated behind `--verbose`) — but is still suppressed by `--quiet`.
- Errors and warnings are never affected by any of the above — they always go to stderr.

## Standard flags

Every tool must support:

| Flag | Alias | Behavior |
|------|-------|----------|
| `--help` | `-h` | Print usage and exit 0 |
| `--version` | `-V` | Print `toolname VERSION` and key dependency version, then exit 0 |
| `--verbose` | `-v` | Report each file as it's acted on (default: silent on success) |
| `--quiet` | `-q` | Suppress all non-error output; overrides `--verbose` |
| `--` | | End of options; remaining args are filenames |

`--dry-run` / `-n` where the tool modifies files in-place.

## `--version` format

```
toolname X.Y.Z
dependency-name version-string   # e.g. cpdfsqueeze Version 2.3 …
```

If a required dependency is missing, print `dependency: not found` to stderr (still exit 0 from `--version` itself, but the missing dep will surface as an error when the tool is actually used).

## Filename handling

- Accept filenames starting with `-` via `--` end-of-options.
- Warn and skip duplicate filenames rather than processing twice.
- Validate files exist before processing; emit `toolname: 'file' not found, skipping` to stderr.
- **PDF only.** Process paths ending in `.pdf` or `.PDF` only. Any other extension → `toolname: 'file' not a PDF, skipping` (including explicit args). Exit status reflects the skip.
- **Quoted globs.** After option parsing, each remaining argument is a literal path or a glob pattern. Metacharacters: `*`, `?`, `[…]`, and `**` (bash `globstar`). Expand inside the tool so quoted patterns work (`tool '*.pdf'`, `tool 'docs/**/*.pdf'`).
- Empty glob match → `toolname: pattern '…' matched no files, skipping` (never treat the pattern as a literal filename). Contributes to exit 1.
- Non-PDF paths matched by a broad pattern are skipped with the not-a-PDF warning.
- Shared implementation: vendor [`lib/pdftools-globs.sh`](lib/pdftools-globs.sh) into each bash tool repo and `source` it. Set `TOOL_NAME` then call `pdftools_expand_args files`. Python tools mirror the same semantics.
- **Symlink-safe `SCRIPT_DIR`.** Install puts a symlink in `/usr/local/bin`; resolve before sourcing so `lib/` is found in the tool repo: `SCRIPT_DIR="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")" && pwd)"`. Do not use `dirname "$0"` alone — that resolves to `/usr/local/bin`.
- **macOS bash 3.2.** Shared bash helpers and CLI scripts must run on `/bin/bash` 3.2 (no `nameref` / `local -n`, no `declare -A`, no `mapfile`, no `globstar`). Under `set -u`, guard empty array expansions (`[ "${#arr[@]}" -gt 0 ]`) before referencing `"${arr[@]}"`. Use portable array/`eval` patterns and implement `**` via `find` when needed.
- **Live viewer smoke.** Never open stub/`printf` PDF bytes in PDF Expert or Preview. Use a valid minimal PDF (or future `pdfblank`) for real-app checks; mock-`open` bats may keep stubs.

## In-place file modification

When a tool modifies files in-place:

- Write output to a `mktemp` temp file **in the same directory** as the source (same filesystem → atomic `mv`).
- Swap the temp file over the original **only if the result is actually better** (smaller, valid, etc.).
- Copy **file permissions** (`chmod`) and **extended attributes** (`xattr`) from the original to the temp file before the swap.
- Clean up the temp file on exit/interrupt via `trap`.

## Batch / directory mode

- `.` or `--all` / `-a` processes all `*.pdf` / `*.PDF` files in the current directory (non-recursive).
- Cannot combine `--all` with explicit filenames; error and exit 1 if attempted.
- No *implicit* recursive directory walking — `.` / `--all` stay cwd-only. Recursion happens only when the user writes `**` in a pattern (or composes with `find`).

## Testing

- Each tool has a bats test suite under `tests/`.
- Tests use mock backends — no real documents required to run the suite.
- A tracked pre-commit hook lives in `hooks/`; install with `bash hooks/install.sh`.

## Repo structure

Every tool repo contains:

| File / directory | Purpose |
|------------------|---------|
| `toolname` | The script itself |
| `README.md` | Usage, options, installation, requirements, how it works |
| `CLAUDE.md` | Context for Claude Code: what the tool does, structure, dependencies, design decisions, pointer to CONVENTIONS.md |
| `hooks/pre-commit` | Runs the bats suite before every commit |
| `hooks/install.sh` | Symlinks hooks into `.git/hooks/` |
| `tests/toolname.bats` | Bats test suite |
| `AAR.md` | After action review log (POOGI record) |
| `NEXT-SESSION.md` | Open questions and carry-over items for the next session |

## Adding a tool to the suite

Adding a tool touches three places in `pdftools`, all in the same change:

1. `TOOLS=(…)` and `doctor_check_tool()` in `pdftools`
2. The tools table in `README.md`
3. The dependency list in `README.md` (e.g. the `cpdf —` line)

Create the GitHub repo before (or together with) the installer change — a fresh-machine install clones from it. Installing the symlink into `/usr/local/bin` needs `sudo` (the directory is root-owned).
