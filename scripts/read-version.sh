# Shared VERSION-file parser. Source this file; do not execute it.
# VERSION is inert data: never source it (a stray exit or set -x would break
# every reader). Callers: build-app.sh, release.sh, auto-update.sh.
#
#   read_version_field FILE KEY   — FILE may be "-" to read stdin
read_version_field() {
    _rv_file="$1"
    _rv_key="$2"
    if [ "$_rv_file" = "-" ]; then
        sed -n "s/^[[:space:]]*${_rv_key}=//p" | head -1 | tr -d '"'"'"' \t\r'
    else
        sed -n "s/^[[:space:]]*${_rv_key}=//p" "$_rv_file" 2>/dev/null | head -1 | tr -d '"'"'"' \t\r'
    fi
}
