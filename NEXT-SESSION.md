# Next Session

## Completed last session

- [x] ~~Pinned `pdfocr` to `v1.6.0` (multi-backend OCR, `--describe`, `-p`/`--preset`, sidecar `--images`), added optional `pymupdf` + `imgcrush` checks to `pdftools doctor` with bats test #29, updated `README.md` + `docs/index.html`, and published GitHub Releases `pdfocr v1.6.0` and `pdftools v1.1.4`~~
- [x] ~~Built umbrella `pdftools` CLI (`install`, `update`, `uninstall`, `status`/`list`, `doctor`, `test`, `completion zsh|bash`) and updated GitHub Pages site (`docs/index.html`)~~
- [x] ~~Fixed `lib/pdftools-globs.sh` (quoted globs with spaces, multi-level `**`, literal glob characters) and synced across all bash tools~~
- [x] ~~Released all 10 suite tools and pinned them in `VERSIONS` (`v1.1.0`), added `pdflogo v1.2.0` default-logo doctor check (`v1.1.1`), added autoload zsh/bash completions (`v1.1.2`), and added `pdftools update` self-re-exec (`v1.1.3`)~~
- [x] ~~Verified on macOS: `pdftools doctor` 36 ok / 0 warnings / 0 failures; `pdftools test` 11/11 passing~~

## Immediate

- Decide whether to flip `marekkowalczyk/pdfclean` to public on GitHub (`gh repo edit marekkowalczyk/pdfclean --visibility public`) — currently private (cloud token lacked repo-admin scope).

## Follow-ups

- Run follow-up `pdfclean` workflow-PDF edge-case experiments ([MAN-1209](https://linear.app/mandarine/issue/MAN-1209/pdfclean-run-compression-and-edge-case-experiments-on-additional-real)) on real color scans, Quartz Print-to-PDF, `mdtopdf`, `pdfbates`/`pdfsecret`, and e-Doręczenia/ePUAP PDFs.
- **Idea — `pdfblank`:** new suite tool that creates a blank A4 PDF (useful for real-viewer smoke tests and fixture generation).
- After domain(s) registered: restore `superpowers/` specs/plans to the public repo; add `docs/CNAME` + DNS for Pages.
- Add missing GitHub repository descriptions/topics on tool repos (`pdflogo`, `mdtopdf`, `pdfsecret`, `pdfbates`, `pdfstamp`, `pdfclean`, `pdfocr`).

## Carried over

- Consider a `dev/` scaffold for new tools (`CONVENTIONS.md` checklist already covers suite wiring).
- Optional: point `mdtopdf`'s post-convert open at `pdfopen` instead of generic `open`.
- `pdfrem`: if the original turns up on another machine, diff behaviour; optional real-cpdf integration test (skipped when missing).

## Current state

- Suite release: `v1.1.4` (all 10 suite tools pinned in `VERSIONS`, including `pdfocr=v1.6.0`; staggered `RELEASE-QUEUE.md` complete).
- `make test`: 51/51 bats tests pass (`tests/pdftools.bats` + `lib/tests/pdftools-globs.bats`).
- `make lint`: 0 shellcheck warnings.
- macOS verification (`pdftools doctor`): 36 ok, 0 warnings, 0 failures on `v1.1.3` (run `pdftools update && pdftools doctor` on macOS to pull `v1.1.4` / `pdfocr v1.6.0`).

## Process notes

- Suite release = BOM: bump `VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + `RELEASE-QUEUE.md` + GitHub Release in the same sitting; run `make lint && make test` before tagging.
- Unregistered domain candidates never go in git or Pages; specs that might name them stay private until registration.
- Static Pages under `docs/`: ship `.nojekyll` before tagging a suite release that depends on the site.
- Adding a tool = `CONVENTIONS.md` checklist + later pin in `VERSIONS` once released; `/usr/local/bin` may need `sudo` (`ls -ld` first) — hand the user the exact `sudo ln -sf` command; do not attempt in-agent sudo.
- After changes that depend on script location / vendored `lib/`: smoke via `/usr/local/bin/<tool>`, not only the repo path (bats miss the symlink case).
- **PDF smoke fixtures:** never open `printf '%PDF…'` stubs in a real viewer — use a valid minimal PDF (or future `pdfblank`) for live PDF Expert / Preview checks. Mock-`open` bats may keep stubs.
- **Duplicate args:** suite glob helper treats duplicates as a skip that contributes to exit 1.
