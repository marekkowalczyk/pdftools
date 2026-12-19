# Next Session

## Completed last session

- [x] ~~Merged suite review Phase 1+2 across `pdftools` and the nine changed tool repos~~
- [x] ~~Patch-bumped and tagged `pdfa4` `v1.1.2`, `pdfbates` `v1.0.1`, `pdfclean` `v2.0.1`, `pdflogo` `v1.2.1`, `pdfocr` `v1.6.1`, `pdfopen` `v1.0.1`, `pdfrem` `v1.0.2`, `pdfsecret` `v1.0.1`, `pdfstamp` `v1.2.2`~~
- [x] ~~Pinned those tags in suite `v1.1.5` and published the GitHub Releases~~
- [x] ~~Verified: `make lint` clean; `make test` 56/56; sibling suites green (`pdfa4` 44, `pdfbates` 29, `pdfclean` 37 bats + 12 unit, `pdflogo` 11, `pdfopen` 19 with 1 skip, `pdfrem` 40, `pdfsecret` 23, `pdfstamp` 46, `pdfocr` 66 passed / 5 skipped)~~

## Immediate

- Start Phase 3 of `REVIEW-PLAN.md` with 3A convention alignment (`pdflogo`, `mdtopdf`, `pdfocr` hooks). Keep 3B flags and 3C new tools on later sittings.
- Run `pdftools update && pdftools doctor` so local checkouts match the `v1.1.5` pins.

## Follow-ups

- Rebase open `pdfclean` PR #5 (`cursor/signed-exit-zero-batch-python-3153`) onto current `master` before merging; it overlaps the optimizer and CLI landed in `v2.0.1`.
- Run follow-up `pdfclean` workflow-PDF edge-case experiments ([MAN-1209](https://linear.app/mandarine/issue/MAN-1209/pdfclean-run-compression-and-edge-case-experiments-on-additional-real)) on real color scans, Quartz Print-to-PDF, `mdtopdf`, `pdfbates`/`pdfsecret`, and e-Doręczenia/ePUAP PDFs.
- **Idea — `pdfblank`:** new suite tool that creates a blank A4 PDF (useful for real-viewer smoke tests and fixture generation).
- After domain(s) registered: restore `superpowers/` specs/plans to the public repo; add `docs/CNAME` + DNS for Pages.
- Add missing GitHub repository descriptions/topics on tool repos (`pdflogo`, `mdtopdf`, `pdfsecret`, `pdfbates`, `pdfstamp`, `pdfclean`, `pdfocr`).

## Carried over

- Consider a `dev/` scaffold for new tools (`CONVENTIONS.md` checklist already covers suite wiring).
- Optional: point `mdtopdf`'s post-convert open at `pdfopen` instead of generic `open`.

## Current state

- Suite release on GitHub is `v1.1.5`. Pins: `pdfclean=v2.0.1`, `pdflogo=v1.2.1`, `pdfstamp=v1.2.2`, `pdfrem=v1.0.2`, `pdfbates=v1.0.1`, `pdfsecret=v1.0.1`, `mdtopdf=v1.0.1`, `pdfocr=v1.6.1`, `pdfa4=v1.1.2`, `pdfopen=v1.0.1`.
- `make test`: 56/56 bats tests pass (`tests/pdftools.bats` + `lib/tests/pdftools-globs.bats`).
- `make lint`: 0 shellcheck warnings.
- `marekkowalczyk/pdfclean` is public on GitHub.
- Phase 3 of `REVIEW-PLAN.md` is not started.

## Process notes

- Suite release = BOM: bump `VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + `RELEASE-QUEUE.md` + GitHub Release in the same sitting; run `make lint && make test` before tagging.
- After merging a review phase, patch-bump each changed tool, tag, then cut the suite BOM before starting the next phase. Do not archive while sibling work is still unmerged or unpinned.
- Do not tag feature-branch SHAs whose `VERSION` / `VERSIONS` still name the previous release.
- Before opening a tool PR, merge or rebase the default branch if the feature branch is behind.
- Commit each review phase before starting the next; rename the branch if the name no longer matches the work.
- Run suite bats/`make test` outside the sandbox; git `Operation not permitted` under bats tmp is an environment failure, not a product failure.
- `pdflogo` visual `make test` needs Homebrew `python3` with Pillow. `bash -lc` resolves Apple `/usr/bin/python3`, which has no PIL.
- Unregistered domain candidates never go in git or Pages; specs that might name them stay private until registration.
- Static Pages under `docs/`: ship `.nojekyll` before tagging a suite release that depends on the site.
- Adding a tool = `CONVENTIONS.md` checklist + later pin in `VERSIONS` once released; `/usr/local/bin` may need `sudo` (`ls -ld` first) — hand the user the exact `sudo ln -sf` command; do not attempt in-agent sudo.
- After changes that depend on script location / vendored `lib/`: smoke via `/usr/local/bin/<tool>`, not only the repo path (bats miss the symlink case).
- **PDF smoke fixtures:** never open `printf '%PDF…'` stubs in a real viewer — use a valid minimal PDF (or future `pdfblank`) for live PDF Expert / Preview checks. Mock-`open` bats may keep stubs.
- **Duplicate args:** suite glob helper treats duplicates as a skip that contributes to exit 1.
- **`pdfrem` stamps:** `cpdf -remove-text` can grow a squeezed file; detect `/CPDFSTAMP` rather than trusting size alone. Keep the size heuristic only as fallback when the marker is absent.
