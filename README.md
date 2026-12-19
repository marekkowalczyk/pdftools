# pdftools

A **versioned suite** of Unix CLI tools for PDF document production. Each tool lives in its own repository and ships its own releases. This repository is the **bundle**: installer, conventions, and a bill of materials (BOM) that pins which tool versions belong together.

**Current suite release:** [v1.1.6](https://github.com/marekkowalczyk/pdftools/releases/tag/v1.1.6)  
**Site:** [marekkowalczyk.github.io/pdftools](https://marekkowalczyk.github.io/pdftools/)

## Tools

| Tool | What it does | Suite pin |
|------|--------------|-----------|
| [pdfclean](https://github.com/marekkowalczyk/pdfclean) | Surgical image and structural PDF compression | v2.0.2 |
| [mdtopdf](https://github.com/marekkowalczyk/mdtopdf) | Convert Markdown to PDF via Pandoc | v1.0.1 |
| [pdfocr](https://github.com/marekkowalczyk/pdfocr) | Extract PDFs to Markdown + figures (Mistral OCR, Chandra, PyMuPDF, pdftotext) | v1.6.1 |
| [pdflogo](https://github.com/marekkowalczyk/pdflogo) | Stamp a logo onto a PDF | v1.2.1 |
| [pdfstamp](https://github.com/marekkowalczyk/pdfstamp) | Add filename watermark to a PDF | v1.2.2 |
| [pdfrem](https://github.com/marekkowalczyk/pdfrem) | Remove stamped-on text (e.g. from pdfstamp) from a PDF | v1.0.2 |
| [pdfbates](https://github.com/marekkowalczyk/pdfbates) | Add Bates numbers to a PDF | v1.0.1 |
| [pdfsecret](https://github.com/marekkowalczyk/pdfsecret) | Add "Tajemnica przedsiębiorstwa" overlay | v1.0.1 |
| [pdfa4](https://github.com/marekkowalczyk/pdfa4) | Normalize pages to A4 (fit, white pad) | v1.1.2 |
| [pdfopen](https://github.com/marekkowalczyk/pdfopen) | Open PDFs in PDF Expert | v1.0.1 |

Pins live in [`VERSIONS`](VERSIONS). All 10 suite tools are pinned in `v1.1.6`.

## How the suite is versioned

- **Tools** release independently (semver tags + GitHub Releases).
- **`pdftools`** releases are BOM snapshots: each suite release records the tool tags in `VERSIONS`, usually in the same sitting as a tool release.
- See [CHANGELOG.md](CHANGELOG.md) for suite history.

## Install

```bash
git clone https://github.com/marekkowalczyk/pdftools.git
cd pdftools
./pdftools install        # or: bash install.sh
```

This links `pdftools` itself and, for each pin in `VERSIONS`, clones the tool repo (if missing) into the parent directory (`~/repos/<tool>`), checks out that tag, sets up any Python `.venv`, and symlinks the script to `/usr/local/bin`. If `/usr/local/bin` is root-owned, `pdftools` prints the exact `sudo ln -sf` commands to finish linking.

To install all 10 suite tools from their latest default branches (`master`/`main`) instead of waiting for `VERSIONS` pins:

```bash
pdftools install --head
```

## Managing the suite (`pdftools`)

Once `pdftools` is on `PATH`, use it as the umbrella command for the suite:

| Command | What it does |
|---------|--------------|
| `pdftools install [TOOL...]` | Clone, check out pinned tag (or default branch with `--head`), set up deps, and symlink to `$BINDIR` |
| `pdftools update [TOOL...]` | Pull `pdftools` (refreshing `VERSIONS`), then update tools to pins (or fast-forward default branches with `--head`) |
| `pdftools uninstall [TOOL...]` | Remove symlinks from `$BINDIR` (use `--all` for everything; git repos are never deleted) |
| `pdftools status [TOOL...]` | Show each tool's `VERSIONS` pin, checked-out ref, git state, and symlink status (alias: `list`) |
| `pdftools doctor [TOOL...]` | Verify `git`, `PATH`, symlinks, Python `.venv`s, and per-tool external dependencies |
| `pdftools test [TOOL...]` | Run test suites across `pdftools` and cloned tools |
| `pdftools completion <zsh\|bash\|install\|uninstall>` | Print or install autoload shell tab-completions (also refreshed automatically by `install` / `update` without touching `~/.zshrc`) |

Common options:

- `--head` / `--pinned` — switch between latest default branch (`master`/`main`) and `VERSIONS` pins (default: `pinned`, overrideable via `PDFTOOLS_CHANNEL=head`)
- `-a`, `--all` — include all suite tools
- `--prefix DIR` / `--bin-dir DIR` / `--repos-dir DIR` — override install layout (env: `PDFTOOLS_PREFIX`, `PDFTOOLS_BIN_DIR`, `PDFTOOLS_REPOS_DIR`)
- `-n`, `--dry-run`, `-v`, `--verbose`, `-q`, `--quiet`, `-V`, `--version`, `-h`, `--help`

`install.sh` remains as a thin wrapper around `pdftools install`.

## Conventions

All tools follow shared [CLI and Unix citizenship conventions](CONVENTIONS.md) — error format, output verbosity, standard flags, in-place file handling, and testing requirements.

## Dependencies

- `cpdf` — pdflogo, pdfstamp, pdfrem, pdfbates, pdfsecret, pdfa4 (optional for pdfclean)
- `pikepdf` + `Pillow` (`.venv`), optional `jpegtran` — pdfclean
- `requests` + `python-dotenv` (`.venv`), optional `pymupdf`, `pdftotext`, `imgcrush` — pdfocr
- `pandoc`, `exiftool`, `yq` — mdtopdf
- macOS `open` / PDF Expert — pdfopen
- See each tool's repo for its full dependency list

## License

[MIT](LICENSE)
