#!/usr/bin/env bash
# Backwards-compatible wrapper for `pdftools install`.
# Prefer calling `pdftools install` directly once linked on PATH.

set -euo pipefail

SUITE_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ -n "${PREFIX:-}" ] && [ -z "${PDFTOOLS_PREFIX:-}" ]; then
    export PDFTOOLS_PREFIX="$PREFIX"
fi

exec "$SUITE_DIR/pdftools" install "$@"
