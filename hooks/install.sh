#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
HOOKS_DIR="$REPO_ROOT/.git/hooks"

mkdir -p "$HOOKS_DIR"
hooks=("$SCRIPT_DIR/pre-commit")
for hook in "${hooks[@]}"; do
    chmod +x "$hook"
    ln -sf "$hook" "$HOOKS_DIR/$(basename "$hook")"
done
