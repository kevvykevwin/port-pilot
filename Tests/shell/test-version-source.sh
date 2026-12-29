#!/bin/sh
# The marketing version drifted across four places before VERSION existed
# (6327e66). After that, each script copied its own parser (d71950b), so a
# format change in one reader would silently disagree with the others.
# VERSION stays inert data: scripts parse it, they never source it, and only
# scripts/read-version.sh may contain the parser.
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

HELPER="$ROOT/scripts/read-version.sh"
[ -f "$HELPER" ] || fail "scripts/read-version.sh is missing — parse VERSION only through that helper"

# Hardcoded bundle versions in the builder are the original drift.
BUILD_APP="$ROOT/scripts/build-app.sh"
[ -f "$BUILD_APP" ] || fail "scripts/build-app.sh is missing"
if grep -E -q 'CFBundleShortVersionString</key>[[:space:]]*<string>[0-9]' "$BUILD_APP"; then
    fail "scripts/build-app.sh hardcodes CFBundleShortVersionString — stamp \$VERSION from the VERSION file"
fi
if grep -E -q '<string>[0-9]+\.[0-9]+\.[0-9]+</string>' "$BUILD_APP"; then
    fail "scripts/build-app.sh hardcodes a version string — read VERSION and BUILD from the VERSION file"
fi
grep -q '\$VERSION' "$BUILD_APP" || fail "scripts/build-app.sh must stamp \$VERSION from the VERSION file"
grep -q '\$BUILD' "$BUILD_APP" || fail "scripts/build-app.sh must stamp \$BUILD from the VERSION file"

# No other script may carry its own VERSION=/BUILD= parser.
for script in "$ROOT"/scripts/*.sh; do
    base="$(basename "$script")"
    [ "$base" = "read-version.sh" ] && continue
    if grep -E -q "s/.*VERSION=|s/.*BUILD=|read_version_field\(\)" "$script"; then
        fail "$base parses VERSION itself — source scripts/read-version.sh and call read_version_field"
    fi
    case "$base" in
        build-app.sh|release.sh|auto-update.sh)
            grep -q 'read-version.sh' "$script" || fail "$base must source scripts/read-version.sh"
            ;;
    esac
done

# The helper must actually read the live VERSION file.
# shellcheck source=../../scripts/read-version.sh
. "$HELPER"
VERSION="$(read_version_field "$ROOT/VERSION" VERSION)"
BUILD="$(read_version_field "$ROOT/VERSION" BUILD)"
[ -n "$VERSION" ] || fail "read_version_field could not parse VERSION= from VERSION"
[ -n "$BUILD" ] || fail "read_version_field could not parse BUILD= from VERSION"

# A sourced VERSION file would execute a stray exit; parsing must ignore it.
PROBE="$(mktemp)"
printf 'VERSION=9.9.9\nBUILD=42\nexit 1\n' > "$PROBE"
GOT="$(read_version_field "$PROBE" VERSION)"
rm -f "$PROBE"
[ "$GOT" = "9.9.9" ] || fail "parser must treat VERSION as data, not a sourced script (got '$GOT')"

printf 'PASS: version is read only through scripts/read-version.sh (VERSION=%s BUILD=%s)\n' "$VERSION" "$BUILD"
