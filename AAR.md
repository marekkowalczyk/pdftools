# After Action Review

Continuous improvement log. Each session ends with a brief review: what went well, what didn't, what to change. This is the POOGI (Process Of Ongoing Improvement) record for this project.

## 2026-12-23 — Suite pin notes landed after v1.1.7

**What went well:**
- Every tool `NEXT-SESSION.md` that named the suite release now records `v1.1.7`. No open pull requests remain on the suite or those tool repos.

**What we'll do differently:**
- After the tool pin notes merge, close the suite `NEXT-SESSION.md` item that asked for those updates, so the next sitting does not repeat them.

---

## 2026-12-23 — Suite v1.1.7 tagged after the BOM merge

**What went well:**
- `pdftools` #24 merged with `VERSION` `1.1.7` and the Phase 3A pins. `make lint` and `make test` passed on that merge commit before the tag.
- Tagged and published `v1.1.7` at `2f3a36e`.

**What we'll do differently:**
- After the suite tag, bump the suite pin in every tool `NEXT-SESSION.md` that names it. `pdfbates`, `pdfsecret`, and `pdfopen` have no such file.

---

## 2026-12-22 — Phase 3A tool tags and suite v1.1.7 BOM

**What went well:**
- VERSION-bump PRs landed on the default branches before tagging: `pdflogo` `v1.2.2` at `5bca255`, `mdtopdf` `v1.0.2` at `4d5426c`, `pdfocr` `v1.6.2` at `e38bc5f`.
- Tool GitHub Releases were published from those tags before the suite BOM branch.

**What didn't go well:**
- The suite tag cannot move until the `v1.1.7` BOM merges. A feature-branch SHA is not the release.

**What we'll do differently:**
- After the BOM merge, tag `pdftools` `v1.1.7`, publish the suite GitHub Release, then bump the suite pin in every tool `NEXT-SESSION.md`.

---

## 2026-12-19 — Re-close after v1.1.6 handoff


**What went well:**
- Re-fetch of all 11 suite remotes found clean trees, zero unpushed commits, and no open PRs; `v1.1.6` and `pdfclean` `v2.0.2` GitHub Releases are published.
- Re-measured: `make lint` clean; `make test` 56/56; `pdfclean` 41 bats + 15 unit; `pdftools doctor` 48 ok / 2 optional warnings / 0 failures.

**What didn't go well:**
- **User correction:** a finished merge/test/tag/release chain was reported as hanging. The command had already published `v1.1.6`; `make test` in that chain takes about a minute and the approval wait made it look stuck.
- Detached pin checkouts still carried tag-era `NEXT-SESSION.md` files that said "push the unpushed commit", even after default-branch notes were current. **User correction:** asked to close again just in case.
- `pdfa4`, `pdfrem`, and `pdfstamp` default-branch notes still named suite `v1.1.5`.

**What we'll do differently:**
- Before calling a merge/release command hung, check `gh pr view` and `gh release view`; do not re-run a chain that already tagged.
- After `pdftools update`, check out each tool default branch before reading `NEXT-SESSION.md` — **recurring** with the earlier 2026-12-19 handoff; already in Process notes.
- After a suite BOM, bump the suite pin named in every tool `NEXT-SESSION.md` current-state line, not only the Phase 3A repos.

---

## 2026-12-19 — pdfclean PR #5 merge, v2.0.2, suite v1.1.6, Phase 3 handoff

**What went well:**
- Merging `origin/master` into the conflicting PR kept the signed-skip exit 0 and streaming `--batch` worker while retaining v2.0.1 Stage 2 input selection, so the later squash merge did not drop either side.
- The patch bump landed only after `VERSION` still said `2.0.1` on merged master; tag `v2.0.2` and suite `v1.1.6` then shipped together with the usual BOM files.
- Re-measured after the pin: `make lint` clean; `make test` 56/56; `pdfclean` 41 bats + 15 unit; `pdftools doctor` 48 ok / 2 optional warnings / 0 failures.

**What didn't go well:**
- The previous close left `pdfclean` PR #5 as a follow-up. After the conflict fix and merge, master was still unreleased and unpinned, and the handoff files still told the next session to rebase that PR. **User correction:** archive was proposed only after being asked whether remotes were up to date.
- Pinned `pdftools update` checkouts carry the tag's `NEXT-SESSION.md`, which lags the later docs-only close commits on the default branches.
- This close is partly reconstructed after context compaction.

**What we'll do differently:**
- If a tool PR lands on `master` after the last tag, patch-bump, tag, and pin it in a suite BOM before starting the next review phase — promoted to `NEXT-SESSION.md` Process notes.
- After a suite merge, do not archive until sibling PRs are merged, patch tags exist, and `VERSIONS` pins those tags — **recurring (4th)** with 2026-12-13, 2026-12-18, and earlier 2026-12-19; already in Process notes, still missed until asked.
- Before Phase 3A edits, check out the tool default branch and read `NEXT-SESSION.md` there — promoted to `NEXT-SESSION.md` Process notes.

---

## 2026-12-19 — Phase 1+2 merge, patch tags, suite v1.1.5, Phase 3 handoff

**What went well:**
- Merging `pdftools` first made the sibling glob-helper drift visible, so the nine unpublished tool branches were pushed, reviewed as PRs, and squash-merged before any tag.
- Patch `VERSION` bumps landed in a separate sitting after the behavior merges, then tool tags, GitHub Releases, and the `pdftools` `v1.1.5` BOM (`VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + `RELEASE-QUEUE.md`) shipped together.
- Re-measured suites after the BOM: `make lint` clean; `make test` 56/56; sibling suites `pdfa4` 44/44, `pdfbates` 29/29, `pdfclean` 37 bats + 12 unit, `pdflogo` 11/11 plus visual placement, `pdfopen` 19 (1 skip), `pdfrem` 40/40, `pdfsecret` 23/23, `pdfstamp` 46/46, `pdfocr` 66 passed / 5 skipped.

**What didn't go well:**
- The previous close left sibling Phase 1+2 commits local-only and `NEXT-SESSION.md` still saying "nothing has been published" after `pdftools` `#16` had already merged. Archive was not actually safe.
- `pdfocr` was one docs commit behind `origin/master`; opening the PR without merging that first would have dropped backlog notes.
- `bash -lc` uses Apple `/usr/bin/python3` without Pillow, so `pdflogo` `make test` failed until the visual check ran under Homebrew `python3`.
- This close is partly reconstructed after context compaction.

**What we'll do differently:**
- After a suite merge, do not archive until sibling PRs are merged, patch tags exist, and `VERSIONS` pins those tags — **recurring (3rd)** with 2026-12-13 and 2026-12-18; promoted to `NEXT-SESSION.md` Process notes.
- Before opening a tool PR, merge or rebase the default branch if the feature branch is behind.
- Run `pdflogo` `make test` with Homebrew `python3` on `PATH` (`python3 -c 'import PIL'`), not a login shell that resolves `/usr/bin/python3`.

---

## 2026-12-18 — Suite review Phase 1+2: correctness, helpers, session close

**What went well:**
- `REVIEW-PLAN.md` kept a 10-repo pass coherent across an interrupted agent: Phase 1 correctness, then Phase 2 helper/perf, with an explicit "do not start Phase 3 until this is committed" gate.
- Re-running every suite (`make lint && make test` on `pdftools` 56/56, plus sibling bats/pytest) before commit caught that the working tree was already green; the remaining work was verification plus the unfinished Phase 2 items.
- Local `cpdf` 2.9.1 experiment showed `/CPDFSTAMP` is real and that `-remove-text` can grow a squeezed file — the old size heuristic was a false "no stamp" and is now covered by bats.

**What didn't go well:**
- The first agent stopped after Phase 1 with uncommitted work in seven repos; Phase 2 then landed uncommitted in ten. Nothing was reviewable until this close.
- Sandbox `make test` failed on git writes under bats tmpdirs (`Operation not permitted`); the suite needs an unsandboxed run. Easy to misread as a product failure.
- Tagging was requested as "if it's a good idea" while tool `VERSION` strings and `pdftools` `VERSIONS` still pin the previous releases — tagging now would publish unbumped SHAs.

**What we'll do differently:**
- After a multi-repo review phase, commit (and rename the branch if the name no longer matches) before starting the next phase.
- Run suite bats/`make test` outside the sandbox; treat git `Operation not permitted` in bats tmp as an environment issue, not a red suite.
- Tag only after merge-ready commits, patch `VERSION` bumps, and a `pdftools` BOM (`VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + GitHub Release) in the same sitting — **recurring** with 2026-12-13 (BOM bump left until asked).

---

## 2026-12-13 — Pin `pdfocr` v1.6.0 & optional `pdfocr` doctor checks (v1.1.4)

**What went well:**
- Single focused PR (#14) bumped `VERSIONS` (`pdfocr=v1.6.0`), `VERSION` (`1.1.4`), `README.md`, `docs/index.html`, `RELEASE-QUEUE.md`, and `CHANGELOG.md`, and added optional `pymupdf` (`-b digital` / `-p digital`) + `imgcrush` (`--crush`) checks to `pdftools doctor`.
- Added isolated-`PATH` bats coverage (#29) verifying `.venv` + optional `pdfocr` dependencies; full suite passed (`51/51` bats tests, 0 `shellcheck` warnings) plus live `./pdftools doctor pdfocr` smoke check.
- Tagged and published both GitHub Releases (`pdfocr v1.6.0` and `pdftools v1.1.4`) in the same sitting.

**What didn't go well:**
- The `pdfocr` feature PRs (#5 and #6) wrapped without proactively kicking off the `pdftools` BOM + `doctor` update until the user asked.

**What we'll do differently:**
- Keep the BOM release note active across sibling tool repos too: after merging a release-worthy tool PR, immediately offer/run the tool tag + `pdftools` BOM/`doctor` bump in the same sitting.

---

## 2026-12-11 — Umbrella pdftools CLI, autoload completions, self-re-exec, full suite release (v1.1.0–v1.1.3)

*(Note: this session crossed context compaction; earlier steps before v1.1.2 are reconstructed from git history and session summary.)*

**What went well:**
- TRIZ design passes before coding (brand-neutral `pdflogo` config, autoload zsh/bash completions without modifying `~/.zshrc`) converged on zero-config, idempotent layouts with no rework on the core design.
- Shipping `pdftools doctor` and `pdftools test` gave single-command macOS verification (`36 ok, 0 warnings, 0 failures`; `11/11` tool suites passing).
- Automated bats tests (`50/50`) and `shellcheck` (`make lint`) caught symlink-resolution and Bash 3.2 `set -u` edge cases before touching macOS.

**What didn't go well:**
- **User correction:** User had to specify asking questions **one by one in a picker** rather than batching multiple questions together.
- First `pdftools update` from `v1.1.1` into `v1.1.2` did not run the new post-update completion hook because the running `v1.1.1` bash process stayed in memory after `git pull --ff-only`; required a follow-up `v1.1.3` release with `PDFTOOLS_REEXECED=1 exec`.
- **Recurring (2nd occurrence; prior: 2026-11-24):** Bash 3.2 incompatibilities (`set -u` with empty `"${arr[@]}"` expansions, no `declare -A`/`mapfile`/`local -n`) required extra guard passes across new CLI code.
- Cloud agent GitHub token lacked repo-admin scope to flip `marekkowalczyk/pdfclean` visibility to public; left `pdfclean` private for the user to run `gh repo edit` locally.

**What we'll do differently:**
- Self-updating bash scripts must `exec` the newly pulled script (guarded by an env flag) whenever `git pull` advances `HEAD` — **automated** in `pdftools` (`PDFTOOLS_REEXECED=1`) with bats regression test #18.
- Guard all bash array expansions under `set -u` (`[ "${#arr[@]}" -gt 0 ]`) and avoid `declare -A`/`mapfile`/`local -n` across all suite scripts — **promoted** into `CONVENTIONS.md` (`macOS bash 3.2` rule).
- Run `make lint && make test` and sync `RELEASE-QUEUE.md` whenever cutting a suite BOM release — **promoted** to `NEXT-SESSION.md` Process notes.

---

## 2026-11-30 — SCRIPT_DIR vs /usr/local/bin symlink

**What went well:**
- Error (`lib/pdftools-globs.sh: No such file`) pointed straight at `SCRIPT_DIR` resolving to `/usr/local/bin` when invoked via the installer symlink.
- One-line `realpath "${BASH_SOURCE[0]}"` fix applied suite-wide; documented in `CONVENTIONS.md` so new tools inherit it.
- Live symlink meant the fix was on PATH immediately without reinstall.

**What didn't go well:**
- Glob retrofit shipped with `dirname "$0"` — bats call the repo path, so they never exercised the install layout. First real `/usr/local/bin/pdfstamp` use failed.
- `pdfopen` was on `TOOLS` but not pinned/`ln`'d; `command not found` until the user ran `sudo ln -sf …`. Agent `sudo` cannot prompt for a password.
- **Recurring (from 2026-09-30):** root-owned `/usr/local/bin` — hand the user the exact `sudo ln -sf` command instead of attempting sudo in-agent.

**What we'll do differently:**
- After any change that sources `lib/` (or otherwise depends on script location): smoke via `command -v tool` / `/usr/local/bin/tool`, not only `./tool` from the repo.
- New/unpinned tools: after creating the repo, give the user `sudo ln -sf ~/repos/<tool>/<tool> /usr/local/bin/<tool>` in the same reply (do not wait for `VERSIONS` pin).
- Keep `SCRIPT_DIR="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")" && pwd)"` as the suite preamble (already in `CONVENTIONS.md`).

---

## 2026-11-24 — pdfopen + suite-wide globs

**What went well:**
- Design locked before code (name `pdfopen`, PDF Expert only, PDF-only paths, `**` when written, suite-wide helper vendored per repo) — implementation matched the contract.
- Canonical `lib/pdftools-globs.sh` + bats, then copy into tools, kept behavior aligned without a runtime suite dependency.
- `pdfopen` public repo + push landed in the same sitting as the scaffold.

**What didn't go well:**
- **User correction:** live smoke used invalid `printf` PDF stubs; PDF Expert correctly reported them corrupted. Unit mocks are fine; real-viewer smoke needs valid PDFs (or future `pdfblank`).
- Bash 3.2 (macOS `/bin/bash`) has no nameref/`globstar` — helper had to be rewritten + `find` fallback for `**` after first bats failures.
- Duplicate-filename exit status changed to 1 (skip counts as failure); existing bats expected 0 until updated.

**What we'll do differently:**
- For any real PDF Expert/Preview smoke: use a valid minimal PDF (xref/trailer) or wait for `pdfblank` — never open stub bytes in a viewer.
- Queue `pdfblank` (blank A4 PDF creator) as a future suite tool; do not invent ad-hoc fixture generators in smoke scripts.
- On macOS, assume bash 3.2 for shared helpers unless the shebang guarantees otherwise; avoid `local -n` and rely on `find` for `**`.

---

## 2026-11-08 — Suite BOM v1.0.0; Pages; staggered release plan

**What went well:**
- Design first (definition of released, workflow queue, same-sitting suite bump) before cutting `v1.0.0`, so `VERSIONS` + pin-aware `install.sh` matched an agreed contract (2 pins live: pdfa4, pdfocr; Pages 200).
- Domain candidates stayed out of the public tree; specs/plans moved to personal store for the same reason.

**What didn't go well:**
- **User correction:** earlier this same day the close said “do not create GitHub Releases for `pdftools`” — that rule is obsolete. The suite is now a versioned BOM; tool releases still stagger separately.
- **User correction:** holding specs/plans private is **temporary** (unregistered domain leakage), not a permanent “design docs stay off-repo” policy. First write-up treated it as standing privacy.
- Pages first builds failed until `docs/.nojekyll`; `v1.0.0` was tagged before that fix, so the release tip lagged HEAD until the tag was moved.

**What we'll do differently:**
- Treat `pdftools` GitHub Releases as expected whenever `VERSIONS` changes (same sitting as the tool publish).
- Keep unregistered domain names out of git/Pages; after domains are registered, restore `superpowers/` specs/plans to the repo (scrub leftover candidates).
- When shipping Pages + a suite tag in one sitting: add `.nojekyll` (if static HTML) **before** tagging, or move the tag to HEAD before calling the release done.

---

## 2026-11-08 — pdfa4 added; suite made public; tool repos repaired

**What went well:**
- New-tool checklist held: `install.sh` TOOLS + README table + cpdf deps in one change, then install symlink.
- Root-owned empty-ish `pdfbates` / `pdfsecret` fixed by renaming aside and re-cloning as the user (no sudo password needed).
- User clarified tool semver stays on tool repos; **superseded later the same day** — `pdftools` itself is now BOM-released (see entry above).

**What didn't go well:**
- First pass left `pdftools` wiring uncommitted until the user asked to “update pdftools and install”; should have finished the suite commit in the same breath as creating the tool (recurring theme from 2026-09-30 pdfrem close).
- `AskQuestion` UI unavailable; interview used letter pickers instead.

**What we'll do differently:**
- When a new tool is created: GitHub repo + `~/repos/<tool>` + suite wiring commit + PATH install in one pass; state the absolute path in the reply.
- ~~Do not create GitHub Releases for `pdftools`~~ — **void**; see 2026-11-08 BOM entry.

---

## 2026-09-30 — Recreated pdfrem and added it to the suite

**What went well:**
- Ran real `cpdf` on a PDF with body text plus a `pdfstamp` stamp *before* designing. That established `-remove-text` only strips `/CPDFSTAMP` marked content, so the tool could be a thin, safe inverse of `pdfstamp` instead of a guess.
- Read `CONVENTIONS.md` and a sibling tool first, so the new repo matched the suite layout on the first pass (33 bats tests, all passing).

**What didn't go well:**
- **User correction:** "Put the repo in `~/repos/` as per convention, then add everything for `pdftools/`." The repo was already in `~/repos/`, but I never said so, and I had left the installer/README wiring as an offer instead of doing it. Two turns for one job.
- A nested `EOF` inside a heredoc (the script's own `usage()`) broke the write; the whole command failed to parse. Recoverable only because nothing had executed.
- `make install` failed: `/usr/local/bin` is root-owned. I could have checked `ls -ld` up front. `pdfrem` is still not on `PATH`; that needs the user's `sudo`.
- The behaviour is reconstructed from a one-line description. The original was never committed and may have done more (or differently); nothing verified against it.
- The real-cpdf claim rests on a manual check; the suite only uses a mock cpdf.

**What we'll do differently:**
- When creating a repo, state its absolute path in the reply. When a new tool is created, do the suite wiring in the same pass (now a checklist in `CONVENTIONS.md`).
- Write any script containing heredocs with the Write tool, not a shell heredoc; or use a distinct outer delimiter.
- Before any `make install` / symlink into `/usr/local/bin`, run `ls -ld /usr/local/bin`; if root-owned, hand the user the `sudo` command immediately.
- Commit a tool to a repo at its first working version. This tool was lost once because it lived on one machine, uncommitted.

---

## 2026-07-07 — Repo audit and GitHub Pages evaluation

**What went well:**
- Quick, accurate audit of README vs. GitHub repos — no drift found, no wasted edits.
- The "no GitHub Pages yet" recommendation was concrete and gave clear criteria for when to revisit.

**What didn't go well:**
- User asked to "commit this" after a no-op verification step. Worth making it clearer upfront when a check produces no changes.

**What we'll do differently:**
- When a verification step finds nothing to change, explicitly say "nothing to commit" before the user asks — don't leave it implied.
