# Release queue

Staggered first public releases for suite tools. **One tool per sitting**, then bump `VERSIONS` and cut a **pdftools** patch/minor release in the same sitting.

Design notes are held privately until custom domain(s) are registered (avoids leaking candidate names); then they can return to the repo.

## Status

| # | Tool | Status | Notes |
|---|------|--------|-------|
| — | pdfa4 | done | public + v1.1.2 (pinned in suite v1.1.6) |
| — | pdfocr | done | public + v1.6.1 (pinned in suite v1.1.6) |
| — | pdfopen | done | public + v1.0.1 (pinned in suite v1.1.6) |
| 1 | pdfstamp | done | v1.2.2 tagged & released (pinned in suite v1.1.6) |
| 2 | pdfrem | done | v1.0.2 tagged & released (pinned in suite v1.1.6) |
| 3 | pdflogo | done | v1.2.1 tagged & released (pinned in suite v1.1.6) |
| 4 | pdfbates | done | public + v1.0.1 (pinned in suite v1.1.6) |
| 5 | pdfsecret | done | public + v1.0.1 (pinned in suite v1.1.6) |
| 6 | pdfclean | done | v2.0.2 tagged & released (pinned in suite v1.1.6) |
| 7 | mdtopdf | done | v1.0.1 tagged & released (pinned in suite v1.1.6) |

## Per-session checklist

1. Set next row to `in_progress`
2. Prep tool repo: LICENSE, CHANGELOG, topics, draft release notes
3. Maintainer smoke-test on a real PDF
4. On approval: public (if needed) + tool GitHub Release
5. Pin in `VERSIONS` → suite `CHANGELOG` → suite GitHub Release
6. Mark row `done`; update `NEXT-SESSION.md`; **stop**
