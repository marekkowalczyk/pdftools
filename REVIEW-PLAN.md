# pdftools Suite Review & Improvement Plan

Created: 2026-12-18
Status: Phase 1 and Phase 2 merged, patch-tagged, and pinned in suite `v1.1.5`. `pdfclean` `v2.0.2` is pinned in suite `v1.1.6`. Phase 3A tool releases `pdflogo` `v1.2.2`, `mdtopdf` `v1.0.2`, and `pdfocr` `v1.6.2` are pinned in suite `v1.1.7`. Phase 3B and 3C not started.

Scope: `pdftools` + all 10 sibling tool repos in `/Users/marekkowalczyk/repos/`.

> [!NOTE]
> Remember repo release conventions from `NEXT-SESSION.md` and `CONVENTIONS.md`:
> - Run `make lint && make test` (or repo's bats/pytest suite) before committing/tagging.
> - Bash helpers and scripts must remain macOS Bash 3.2 compatible (no `local -n`, `declare -A`, `mapfile`, `globstar`; guard empty array expansions under `set -u`).
> - Vendored `lib/pdftools-globs.sh` must be kept byte-for-byte identical across `pdftools` and the 8 bash tools (`pdfa4`, `pdfbates`, `pdfclean`, `pdflogo`, `pdfopen`, `pdfrem`, `pdfsecret`, `pdfstamp`).
> - All sibling repos are currently in detached HEAD at their pinned tags — create/switch to a proper branch (or check default branch) before committing tool changes.
> - Do not use `sudo` in-agent; print exact `sudo ln -sf` commands if `/usr/local/bin` needs changes.

---

## Phase 1: Quick Correctness Pass

- [x] **`pdfbates`** (`~/repos/pdfbates/pdfbates`):
  - Make Bates numbering increment sequentially across multiple files in a batch (instead of resetting to `$start` for every file).
  - Add/update bats tests covering multi-file sequential Bates numbering (e.g., querying page count via `cpdf -pages` and advancing the counter per file).
- [x] **`pdfocr`** (`~/repos/pdfocr/pdfocr`):
  - Add explicit HTTP timeouts (`(10, 120)` / `(10, 300)` / `(10, 600)`) to all Mistral and Datalab `session.post`/`get`/`delete` calls.
  - Subclass `urllib3.Retry` (`_SafePostRetry`) to allow `POST` retry only on `429` (preserving rate-limit retry behavior) while blocking `POST` retries on `500/502/503/504`.
  - Fix stale sidecar cleanup in `write_outputs()` when `manifest is None` and an old `sidecar_dir` exists; write `out_filename` atomically (temp file + `os.replace`) and swap `sidecar_dir` safely (backup rename before replacing, restore on failure).
  - Fix `expand_pdf_args()` to check `not os.path.isfile(arg)` before treating an argument with `[`/`]`/`?`/`*` as a glob (matching `pdftools-globs.sh`).
  - Fix exit-code single-vs-batch check: use `single_input = len(pdf_files) == 1 and not expand_failed` instead of `len(args.pdf_files) == 1`.
  - Add pytest coverage for all fixes.
- [x] **`pdfclean`** (`~/repos/pdfclean/pdfclean`):
  - Fix Stage 2 input selection: only pass `$tmp_opt` to `cpdf -squeeze` when `opt_size < initial_size`; otherwise pass original `$file` (avoid squeezing a bloated Stage 1 output). Track `stage1_ok` to avoid spurious failure message if Stage 1 succeeded with no gain.
  - Add bats regression test.
- [x] **`pdfa4`** (`~/repos/pdfa4/pdfa4`):
  - Track `$mid_tmp` and `$up_tmp` temp files in the global `cleanup()` trap so `INT`/`TERM` never leaks them.
  - Add Linux `stat --format="%a"` fallback alongside `stat -f%Mp%Lp` (also in `pdfrem` and `pdfstamp`).
- [x] **`pdfrem` & `pdfstamp`** (`~/repos/pdfrem/pdfrem`, `~/repos/pdfstamp/pdfstamp`):
  - Add `command -v cpdf >/dev/null 2>&1` pre-flight check before processing files (matching `pdfa4`/`pdfbates`/`pdfsecret`/`pdflogo`).
  - Skip creating/deleting `mktemp` in `pdfstamp --dry-run`.
  - Add bats tests for missing `cpdf`.
- [x] **`pdftools`** (`~/repos/pdftools/pdftools`):
  - Add `--no-completions` to `completion_zsh()` (matching `completion_bash()`).
  - Update bats test for zsh completion.

---

## Phase 2: Performance & Helper Pass

- [x] **`lib/pdftools-globs.sh`** (canonical in `~/repos/pdftools/lib/pdftools-globs.sh`, then sync to all 8 bash tool repos):
  - Replace $O(N^2)$ `eval`+subshell loop in `pdftools_array_contains()` with a Bash 3.2-safe delimited string check (`$'\x1f'` sentinel via `case`).
  - Normalize leading `./` for deduplication so `a.pdf` and `./a.pdf` are detected as duplicates.
  - Add bats tests in `lib/tests/pdftools-globs.bats` (including `./a.pdf` vs `a.pdf` and larger list sanity).
  - Sync byte-for-byte identical copy to `pdfa4`, `pdfbates`, `pdfclean`, `pdflogo`, `pdfopen`, `pdfrem`, `pdfsecret`, `pdfstamp` and run their tests.
- [x] **`pdfa4`** (`~/repos/pdfa4/pdfa4`):
  - Collapse per-page `awk` subprocess forks in `parse_page_info`, `needs_normalize`, and `square_page_range` into the single `awk` pass parsing `cpdf -page-info`.
  - In `preserve` mode, skip one of the two `cpdf -scale-to-fit` rewrites when all pages share the same orientation.
  - Verify against existing `pdfa4` bats suite (2 bats files).
- [x] **`pdfclean`** (`~/repos/pdfclean/lib/pdfclean-optimize.py`, `~/repos/pdfclean/pdfclean`):
  - Cache `raw_bytes = obj.read_raw_bytes()` instead of reading it twice when checking `jpegtran`.
  - Avoid spawning `python -c "import pikepdf, PIL"` unnecessarily when `.venv/bin/python` exists, and add optional batch mode in `pdfclean-optimize.py` to avoid per-file Python startup (or keep single-file CLI compatible).
- [x] **`pdfocr`** (`~/repos/pdfocr/pdfocr`):
  - Reuse a single `requests.Session` across batch files (keep-alive pooling).
  - Check whether image byte streaming fits cleanly without breaking existing unit tests; add only if low-risk.
- [x] **`pdflogo`** (`~/repos/pdflogo/pdflogo`):
  - In `prepare_stamp()`, skip `cpdf "$src" -o "$dest"` when the logo already fits (use `$src` directly) and combine the 3 `awk` calls into 1.
- [x] **`pdftools`** (`~/repos/pdftools/pdftools`):
  - In `update_one_tool()` (pinned mode), skip `git fetch --tags` when `cur_ref == pin`.
  - In `doctor_check_tool()`, add:
    - Vendored `lib/pdftools-globs.sh` SHA drift check against `$SUITE_DIR/lib/pdftools-globs.sh` for all 8 bash tools.
    - `rg` (required for `--fix-unicode`/Unicode error logging) and optional `pandoc-numbering`/`pandoc-include`/`tag` checks for `mdtopdf`.
    - `.venv/bin/python3` fallback check for `pdfclean`.
  - Add bats tests for drift detection and updated `doctor` checks.
- [x] **`pdfrem`**:
  - Investigate whether `cpdf` output/stream check reliably detects `/CPDFSTAMP` without false positives/negatives vs file-size heuristic; implement if verified cleanly against local `cpdf` (or keep fallback).

---

## Phase 3: Alignment & High-Value Features

### 3A. CONVENTIONS.md Alignment
- [x] **`pdflogo`**:
  - Add `--dry-run` / `-n` and `--all` / `-a` / `.` batch mode.
  - Preserve `chmod` and `xattr` on in-place swap.
  - Include `cpdf` version in `-V` / `--version`.
  - Normalize leading-`-` filenames (`./$file`), check `[ -s "$tmp" ]`, add `INT`/`TERM` trap for per-file `$tmp`.
  - Add `hooks/pre-commit` and expand bats tests.
- [x] **`mdtopdf`**:
  - Fix symlink resolution using `realpath "${BASH_SOURCE[0]}"`.
  - Extract YAML front matter block once and parse all fields in a single `yq` call (supports YAML list `keywords` too).
  - Align CLI flags & behavior with `CONVENTIONS.md`: `-v`/`--verbose`, `-q`/`--quiet`, `-V`/`--version` (remove `-v` alias for version), Rule of Silence, `mdtopdf:` error prefix, aggregate exit status across batch files, `--` before filenames in `pandoc`/`exiftool`/`tag`, add `rg` check to `check_dependencies()`.
  - Migrate personal config from tracked `mdtopdf.conf` to brand-neutral XDG config (`~/.config/mdtopdf/config`) with safe `key=value` parsing (matching `pdflogo v1.2.0`), keeping backward-compatible defaults.
  - Prefer `pdfopen` when available (falling back to `MDTOPDF_OPENER` / `open`).
  - Add `hooks/pre-commit` and bats test suite (`tests/mdtopdf.bats`).
- [x] **`pdfocr`**:
  - Add `hooks/pre-commit` (running pytest excluding `real_ocr`).

### 3B. High-Value New Features
- [ ] **`pdfbates`**: `--prefix`, `--suffix`, `--position`, `--opacity`, `--color`, `--size`, and `--map out.csv` (`file,start,end`).
- [ ] **`pdfsecret`**: `--text`, `--lang pl|en`, `--position`, `--opacity` (evaluate Unicode font support for `Tajemnica przedsiębiorstwa` with `cpdf` if available locally).
- [ ] **`pdflogo`**: `--pages` (e.g., `1` for cover page), `--opacity`, `--list` (list named logos in `$XDG_CONFIG_HOME/pdflogo/`).
- [ ] **`pdfstamp`**: `--position`, `--opacity`, `--color`, `--size`, `--basename` flag.
- [ ] **`pdfa4`**: `--check` (exit 1 if any file is not A4).
- [ ] **`pdfclean`**: `--target-mb N` (adaptive DPI/Q search), `--linearize`, `--max-dpi` / `--jpeg-quality` overrides, `--analyze`/`--info`.
- [ ] **`pdfocr`**: `--pages` range (e.g., `1-5`), `-j`/`--jobs` parallel batch processing.
- [ ] **`pdfopen`**: `--app` / `PDFOPEN_APP` override and optional Preview fallback.
- [ ] **`pdftools`**: `sync-lib` command, `status --json`, `status --outdated`, optional parallel `test -j`.

### 3C. New Tool Candidates (separate repos + suite wiring per `CONVENTIONS.md`)
- [ ] **`pdfblank`** — generate valid blank A4/Letter multi-page PDFs.
- [ ] **`pdfsig`** — inspect digital signature status (`/ByteRange`, `/Sig`) across PDFs.
- [ ] **`pdfmerge` / `pdfsplit`** — combine/extract PDF pages with bookmark preservation.
- [ ] **`pdfinfo`** — concise metadata/geometry/DPI/text-layer summary.

---

## Execution Log

- **2026-12-18 — Phase 1 complete (later committed on `fix/phase1-2-correctness-perf`)**:
  - Branched `fix/phase1-correctness` in all 7 Phase 1 repos (`pdftools`, `pdfbates`, `pdfocr`, `pdfclean`, `pdfa4`, `pdfrem`, `pdfstamp`) from `origin/master` (`origin/main` for `pdfa4`; `pdftools` from local `master`).
  - Verified: `make lint` clean on `pdftools`; `./pdftools test pdftools pdfbates pdfocr pdfclean pdfa4 pdfrem pdfstamp` — **7/7 passed** (no new `shellcheck` warnings on edited sibling bash tools).
  - Note: in `pdfocr`, existing tests explicitly require retrying `POST` on `429` (rate limit), so `_SafePostRetry` retries `POST` only on `429` and blocks `POST` retries on `500/502/503/504`.
  - Next: user runs `/compact`, then proceed to Phase 2, then close session per repo conventions (`AAR.md`, `NEXT-SESSION.md`, `REVIEW-PLAN.md`, `make lint && make test`).
- **2026-12-18 — Phase 2 complete (committed on `fix/phase1-2-correctness-perf`)**:
  - Finished interrupted Phase 2 work across the suite: fast glob dedup + `./` normalization, synced `lib/pdftools-globs.sh`, pdfa4 single-pass page-info, pdfclean jpegtran cache + venv python3 + `--batch`, pdfocr shared HTTP session, pdflogo skip-copy when logo already fits, pdftools skip-fetch + doctor drift/rg/python3 checks.
  - `pdfocr` image streaming skipped: Mistral/Datalab return base64 inside JSON, so HTTP byte streaming does not fit without rewriting the parsers.
  - `pdfrem`: local cpdf 2.9.1 writes `/CPDFSTAMP`; squeezed files can grow after `-remove-text`, so the old size heuristic left stamps in place. Detection now greps `/CPDFSTAMP` (decompressing streams when needed) and keeps the size heuristic as fallback for unmarked/mock PDFs.
  - Verified: `make lint && make test` on `pdftools` (56/56); sibling suites `pdfa4` 44/44, `pdfbates` 29/29, `pdfclean` 37 bats + 12 unit, `pdflogo` 11/11, `pdfopen` 19 (1 skip), `pdfrem` 40/40, `pdfsecret` 23/23, `pdfstamp` 46/46, `pdfocr` 66 passed / 5 skipped.
  - Next: do not tag yet — commits are on a feature branch, tool `VERSION` strings and `pdftools` `VERSIONS` still pin the previous releases. Merge, bump patch versions, then tag + BOM.
- **2026-12-19 — Phase 1+2 released as suite `v1.1.5`**:
  - Merged `pdftools` #16 and the nine sibling Phase 1+2 PRs. Patch-bumped and tagged `pdfa4` `v1.1.2`, `pdfbates` `v1.0.1`, `pdfclean` `v2.0.1`, `pdflogo` `v1.2.1`, `pdfocr` `v1.6.1`, `pdfopen` `v1.0.1`, `pdfrem` `v1.0.2`, `pdfsecret` `v1.0.1`, `pdfstamp` `v1.2.2`. `mdtopdf` stayed at `v1.0.1`.
  - Pinned those tags in `pdftools` `v1.1.5` and published the suite GitHub Release.
  - Verified after the BOM: `make lint` clean; `make test` 56/56; sibling suites unchanged from the Phase 2 counts above, plus `pdflogo` visual placement.
  - Next: Phase 3A. Rebase `pdfclean` PR #5 before merging it.
- **2026-12-19 — pdfclean PR #5 released as suite `v1.1.6`**:
  - Merged `pdfclean` PR #5 onto current `master`, patch-bumped and tagged `pdfclean` `v2.0.2`, and pinned it in `pdftools` `v1.1.6`.
  - Verified: `make lint` clean; `make test` 56/56; `pdfclean` 41 bats + 15 unit; `pdftools doctor` 48 ok, 2 optional warnings, 0 failures.
  - Next: Phase 3A. Check out each tool's default branch before editing; pinned checkouts lag default-branch handoff notes.
- **2026-12-19 — Re-close before Phase 3A**:
  - Re-fetched suite remotes: clean trees, no open PRs, `v1.1.6` published. Re-measured `make lint` clean; `make test` 56/56; `pdfclean` 41 bats + 15 unit; doctor 48 ok / 2 optional warnings / 0 failures.
  - Next: Phase 3A on default branches.
- **2026-12-19 — Phase 3A implemented, not released**:
  - Tool PRs: [pdflogo #9](https://github.com/marekkowalczyk/pdflogo/pull/9), [mdtopdf #38](https://github.com/marekkowalczyk/mdtopdf/pull/38), [pdfocr #12](https://github.com/marekkowalczyk/pdfocr/pull/12). `VERSION` strings are unchanged.
  - Verified: `pdflogo` bats 21/21; `mdtopdf` bats 10/10 plus `test_draft_suffix.sh`; `pdfocr` pytest excluding `real_ocr` 62 passed, 7 skipped, 2 deselected on this Linux runner.
  - Next: merge the tool PRs, patch-bump and tag each changed tool, then cut the suite BOM. Do not start Phase 3B until those pins land.
- **2026-12-19 — Phase 3A tool PRs merged, not released**:
  - Merged [pdflogo #9](https://github.com/marekkowalczyk/pdflogo/pull/9), [mdtopdf #38](https://github.com/marekkowalczyk/mdtopdf/pull/38), and [pdfocr #12](https://github.com/marekkowalczyk/pdfocr/pull/12). `VERSION` strings and suite pins are unchanged.
  - Next: patch-bump and tag `pdflogo`, `mdtopdf`, and `pdfocr`, then cut the suite BOM. Do not start Phase 3B until those pins land.
- **2026-12-22 — Phase 3A released as suite `v1.1.7`**:
  - Tagged and published `pdflogo` `v1.2.2`, `mdtopdf` `v1.0.2`, and `pdfocr` `v1.6.2` from the VERSION-bump merges, then pinned those tags in the `pdftools` `v1.1.7` BOM.
  - Tagged and published [`v1.1.7`](https://github.com/marekkowalczyk/pdftools/releases/tag/v1.1.7) on merge commit `2f3a36e`. `make lint` clean; `make test` 56/56.
  - Updated the suite pin to `v1.1.7` in every tool `NEXT-SESSION.md` that names it. `pdfbates`, `pdfsecret`, and `pdfopen` have no `NEXT-SESSION.md`.
  - Next: Phase 3B when the user asks. Do not start it from this handoff.
