#!/bin/sh
# AGENTS.md is the single agent instruction file. CLAUDE.md must be a symlink
# to it: the two copies drifted after every one-sided edit (see git history of
# 48b12c5, 5ab9295, 5d90674, d501e57). A regular-file copy can drift again.
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
AGENTS="$ROOT/AGENTS.md"
CLAUDE="$ROOT/CLAUDE.md"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

[ -f "$AGENTS" ] || fail "AGENTS.md is missing"
[ -e "$CLAUDE" ] || fail "CLAUDE.md is missing — restore it with: ln -sf AGENTS.md CLAUDE.md"
[ -L "$CLAUDE" ] || fail "CLAUDE.md is a regular file, so it can drift from AGENTS.md. Copy any CLAUDE.md-only edits into AGENTS.md, then run: ln -sf AGENTS.md CLAUDE.md"
TARGET="$(readlink "$CLAUDE")"
[ "$TARGET" = "AGENTS.md" ] || fail "CLAUDE.md points at '$TARGET'; it must be a symlink to AGENTS.md (ln -sf AGENTS.md CLAUDE.md)"
[ -f "$CLAUDE" ] || fail "CLAUDE.md is a broken symlink — AGENTS.md must exist"
cmp -s "$AGENTS" "$CLAUDE" || fail "CLAUDE.md does not match AGENTS.md"

printf 'PASS: CLAUDE.md is a symlink to AGENTS.md\n'
