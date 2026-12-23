# Changelog

All notable changes to the **pdftools** suite (installer + bill of materials) are recorded here. Individual tools keep their own changelogs and semver tags.

## [1.1.7] — 2026-12-22

### Changed

- Pin Phase 3A tool releases: `pdflogo` `v1.2.2` (dry-run, batch mode, mode and xattr preservation), `mdtopdf` `v1.0.2` (suite flags, one front-matter parse, XDG config), and `pdfocr` `v1.6.2` (pre-commit hook)

## [1.1.6] — 2026-12-19

### Changed

- Pin `pdfclean` to `v2.0.2` (signed-PDF skips exit 0; multi-file runs stream through one Python `--batch` worker)

## [1.1.5] — 2026-12-19

### Changed

- Pin Phase 1+2 tool releases: `pdfclean` `v2.0.1`, `pdflogo` `v1.2.1`, `pdfstamp` `v1.2.2`, `pdfrem` `v1.0.2`, `pdfbates` `v1.0.1`, `pdfsecret` `v1.0.1`, `pdfocr` `v1.6.1`, `pdfa4` `v1.1.2`, `pdfopen` `v1.0.1`
- Faster vendored glob helper (`./a.pdf` equals `a.pdf`) and `pdftools doctor` checks for helper drift, `mdtopdf` `rg`, and `pdfclean` `.venv/bin/python3`
- Skip `git fetch --tags` on pinned `update` when a tool is already at its pin

## [1.1.4] — 2026-12-13

### Changed

- Pin `pdfocr` to `v1.6.0` (multi-backend `--backend mistral|chandra|digital`, `--model`, `--describe`, `-p`/`--preset` use-case presets, sidecar `--images` + `manifest.json`)
- `pdftools doctor` checks optional `pymupdf` (`-b digital` / `-p digital`) and `imgcrush` (`--crush`) dependencies for `pdfocr`
- Update `pdfocr` description and dependency list in `README.md` and `docs/index.html`

## [1.1.3] — 2026-12-11

### Changed

- `pdftools update` immediately re-execs the newly pulled `pdftools` script whenever `pdftools` itself updates, so new post-update hooks and `TOOLS` entries take effect on the very first run

## [1.1.2] — 2026-12-11

### Added

- Auto-install and refresh autoload shell completions during `pdftools install` / `update` (`$(brew --prefix)/share/zsh/site-functions/_pdftools` for zsh, XDG `bash-completion/completions/pdftools` for bash) without modifying `~/.zshrc` or `~/.bashrc`
- Standalone `pdftools completion install|uninstall`, `--no-completions` opt-out, automatic cleanup on `pdftools uninstall`, and `pdftools doctor` completion status check

## [1.1.1] — 2026-12-11

### Changed

- Pin `pdflogo` to `v1.2.0` (brand-neutral layered XDG/local/named logo config + `--init`)
- `pdftools doctor` checks whether `pdflogo` has a default logo configured

## [1.1.0] — 2026-12-11

### Added

- Umbrella `pdftools` CLI (`install`, `update`, `uninstall`, `status`/`list`, `doctor`, `test`, `completion zsh|bash`)
- `Makefile`, `hooks/pre-commit`, and bats test suite (`tests/pdftools.bats`)
- `-V` standard short alias for `--version` across `CONVENTIONS.md` and the suite
- Pinned all 10 suite tools in `VERSIONS`

### Fixed

- `lib/pdftools-globs.sh`: quoted globs with spaces, multi-level `a/b/**/*.pdf` globstar paths, and literal filenames containing glob metacharacters

### Pins

| Tool | Tag |
|------|-----|
| pdfclean | v2.0.0 |
| pdflogo | v1.1.1 |
| pdfstamp | v1.2.1 |
| pdfrem | v1.0.1 |
| pdfbates | v1.0.0 |
| pdfsecret | v1.0.0 |
| mdtopdf | v1.0.1 |
| pdfocr | v1.3.1 |
| pdfa4 | v1.1.1 |
| pdfopen | v1.0.0 |

## [1.0.0] — 2026-11-08

### Added

- Suite treated as a versioned bill of materials: `VERSIONS` pins tool → git tag
- `install.sh` checks out pinned tags (membership-only tools are skipped until pinned)
- MIT `LICENSE`
- GitHub Pages site under `docs/` (https://marekkowalczyk.github.io/pdftools/)
- `RELEASE-QUEUE.md` for staggered first releases of remaining tools

### Pins

| Tool | Tag |
|------|-----|
| pdfa4 | v1.1.0 |
| pdfocr | v1.3.0 |

Other suite members (`pdfclean`, `pdflogo`, `pdfstamp`, `pdfrem`, `pdfbates`, `pdfsecret`, `mdtopdf`) are listed in the README but not pinned until their release sittings.
