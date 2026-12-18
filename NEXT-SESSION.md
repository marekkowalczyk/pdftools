# Next Session

## Completed last session

- [x] ~~Suite review Phase 1 (correctness) and Phase 2 (helpers/performance) across `pdftools` and the sibling tool repos; vendored `lib/pdftools-globs.sh` synced byte-for-byte~~
- [x] ~~`pdftools doctor` now checks vendored glob-helper drift, `mdtopdf` `rg` + optional filters, and `pdfclean` `.venv/bin/python3`~~
- [x] ~~`pdfrem` detects `/CPDFSTAMP` (decompressing streams when needed) so squeezed stamped files still get cleaned~~
- [x] ~~Verified: `make lint` clean; `make test` 56/56; sibling suites green (`pdfa4` 44, `pdfbates` 29, `pdfclean` 37 bats + 12 unit, `pdflogo` 11, `pdfopen` 19 with 1 skip, `pdfrem` 40, `pdfsecret` 23, `pdfstamp` 46, `pdfocr` 66 passed / 5 skipped)~~

## Immediate

- Push the unpushed Phase 1+2 commits and open PRs (nothing has been published). Do not tag yet: tool `VERSION` strings and `VERSIONS` still pin the previous releases.
- After merge: patch-bump each changed tool, tag, then run the suite BOM sitting (`VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + GitHub Release).

## Follow-ups

- Phase 3 of `REVIEW-PLAN.md`: start with 3A convention alignment (`pdflogo`, `mdtopdf`, `pdfocr` hooks), then 3B flags, then 3C new tools. Do not mix Phase 3 into the Phase 1+2 PRs.
- Run follow-up `pdfclean` workflow-PDF edge-case experiments ([MAN-1209](https://linear.app/mandarine/issue/MAN-1209/pdfclean-run-compression-and-edge-case-experiments-on-additional-real)) on real color scans, Quartz Print-to-PDF, `mdtopdf`, `pdfbates`/`pdfsecret`, and e-Doręczenia/ePUAP PDFs.
- **Idea — `pdfblank`:** new suite tool that creates a blank A4 PDF (useful for real-viewer smoke tests and fixture generation).
- After domain(s) registered: restore `superpowers/` specs/plans to the public repo; add `docs/CNAME` + DNS for Pages.
- Add missing GitHub repository descriptions/topics on tool repos (`pdflogo`, `mdtopdf`, `pdfsecret`, `pdfbates`, `pdfstamp`, `pdfclean`, `pdfocr`).

## Carried over

- Consider a `dev/` scaffold for new tools (`CONVENTIONS.md` checklist already covers suite wiring).
- Optional: point `mdtopdf`'s post-convert open at `pdfopen` instead of generic `open`.

## Current state

- Suite release on GitHub remains `v1.1.4` (pins unchanged, including `pdfocr=v1.6.0`). Phase 1+2 live only as local feature commits until PRs land.
- `make test`: 56/56 bats tests pass (`tests/pdftools.bats` + `lib/tests/pdftools-globs.bats`).
- `make lint`: 0 shellcheck warnings.
- `marekkowalczyk/pdfclean` is public on GitHub.

## Process notes

- Suite release = BOM: bump `VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + `RELEASE-QUEUE.md` + GitHub Release in the same sitting; run `make lint && make test` before tagging.
- Do not tag feature-branch SHAs whose `VERSION` / `VERSIONS` still name the previous release.
- Commit each review phase before starting the next; rename the branch if the name no longer matches the work.
- Run suite bats/`make test` outside the sandbox; git `Operation not permitted` under bats tmp is an environment failure, not a product failure.
- Unregistered domain candidates never go in git or Pages; specs that might name them stay private until registration.
- Static Pages under `docs/`: ship `.nojekyll` before tagging a suite release that depends on the site.
- Adding a tool = `CONVENTIONS.md` checklist + later pin in `VERSIONS` once released; `/usr/local/bin` may need `sudo` (`ls -ld` first) — hand the user the exact `sudo ln -sf` command; do not attempt in-agent sudo.
- After changes that depend on script location / vendored `lib/`: smoke via `/usr/local/bin/<tool>`, not only the repo path (bats miss the symlink case).
- **PDF smoke fixtures:** never open `printf '%PDF…'` stubs in a real viewer — use a valid minimal PDF (or future `pdfblank`) for live PDF Expert / Preview checks. Mock-`open` bats may keep stubs.
- **Duplicate args:** suite glob helper treats duplicates as a skip that contributes to exit 1.
- **`pdfrem` stamps:** `cpdf -remove-text` can grow a squeezed file; detect `/CPDFSTAMP` rather than trusting size alone. Keep the size heuristic only as fallback when the marker is absent.
