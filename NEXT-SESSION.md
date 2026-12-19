# Next Session

## Completed last session

- [x] ~~Merged `pdfclean` PR #5 (signed-PDF skips exit 0; streaming `--batch` optimizer worker) onto current `master`~~
- [x] ~~Released `pdfclean` `v2.0.2` and pinned it in suite `v1.1.6`~~
- [x] ~~Verified: `make lint` clean; `make test` 56/56; `pdfclean` 41 bats + 15 unit; `pdftools doctor` 48 ok, 2 optional warnings, 0 failures~~
- [x] ~~Re-close: remotes clean, no open PRs, default-branch handoff notes current~~
- [x] ~~Merged Phase 3A tool PRs: `pdflogo` #9, `mdtopdf` #38, `pdfocr` #12. Not yet patch-tagged or pinned~~

## Immediate

- Phase 3A tool PRs are merged: [pdflogo #9](https://github.com/marekkowalczyk/pdflogo/pull/9), [mdtopdf #38](https://github.com/marekkowalczyk/mdtopdf/pull/38), and [pdfocr #12](https://github.com/marekkowalczyk/pdfocr/pull/12). Patch-bump, tag, and pin them in a suite BOM before starting Phase 3B.
- `mdtopdf` no longer sources tracked `mdtopdf.conf`. Copy previous personal defaults into `${XDG_CONFIG_HOME:-$HOME/.config}/mdtopdf/config` if daily conversion should keep `lang=pl`, logo, stamp, and the previous author string.
- Keep 3B flags and 3C new tools on later sittings.
- Before editing a tool, check out that repo's default branch and pull. Pinned `pdftools update` leaves siblings detached at tags, and those tags still carry older `NEXT-SESSION.md` files.

## Follow-ups

- Run follow-up `pdfclean` workflow-PDF edge-case experiments ([MAN-1209](https://linear.app/mandarine/issue/MAN-1209/pdfclean-run-compression-and-edge-case-experiments-on-additional-real)) on real color scans, Quartz Print-to-PDF, `mdtopdf`, `pdfbates`/`pdfsecret`, and e-Doręczenia/ePUAP PDFs.
- **Idea — `pdfblank`:** new suite tool that creates a blank A4 PDF (useful for real-viewer smoke tests and fixture generation).
- After domain(s) registered: restore `superpowers/` specs/plans to the public repo; add `docs/CNAME` + DNS for Pages.
- Add missing GitHub repository descriptions/topics on tool repos (`pdflogo`, `mdtopdf`, `pdfsecret`, `pdfbates`, `pdfstamp`, `pdfclean`, `pdfocr`).

## Carried over

- Consider a `dev/` scaffold for new tools (`CONVENTIONS.md` checklist already covers suite wiring).

## Current state

- Suite release on GitHub is `v1.1.6`. Pins: `pdfclean=v2.0.2`, `pdflogo=v1.2.1`, `pdfstamp=v1.2.2`, `pdfrem=v1.0.2`, `pdfbates=v1.0.1`, `pdfsecret=v1.0.1`, `mdtopdf=v1.0.1`, `pdfocr=v1.6.1`, `pdfa4=v1.1.2`, `pdfopen=v1.0.1`.
- `make test`: 56/56 bats tests pass (`tests/pdftools.bats` + `lib/tests/pdftools-globs.bats`).
- `make lint`: 0 shellcheck warnings.
- `pdftools doctor`: 48 ok, 2 optional warnings (`mdtopdf` `tag`, `pdfocr` pymupdf), 0 failures.
- Phase 3A of `REVIEW-PLAN.md` is merged on the tool default branches and not released. Phase 3B and 3C are not started.

## Process notes

- Suite release = BOM: bump `VERSIONS` + `VERSION` + `CHANGELOG.md` + `README.md` + `docs/index.html` + `RELEASE-QUEUE.md` + GitHub Release in the same sitting; run `make lint && make test` before tagging.
- After merging a review phase, patch-bump each changed tool, tag, then cut the suite BOM before starting the next phase. Do not archive while sibling work is still unmerged or unpinned.
- If a tool PR lands on `master` after the last tag, patch-bump, tag, and pin it in a suite BOM before starting the next review phase.
- After a suite BOM, update the suite pin named in every tool `NEXT-SESSION.md` current-state line.
- Do not tag feature-branch SHAs whose `VERSION` / `VERSIONS` still name the previous release.
- Before opening a tool PR, merge or rebase the default branch if the feature branch is behind.
- Read a tool's `NEXT-SESSION.md` from the default branch, not from a detached pin checkout.
- If a merge/release command looks hung, check `gh pr view` and `gh release view` before re-running; `make test` in that chain takes about a minute.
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
