#!/usr/bin/env bash
#=============================================================================
#    GET EXTRACT CHANGES: fetch the changelog extractor from docext
#=============================================================================
# The extractor is maintained by the docext repository.  It is not a runtime
# file of westlakethesis; CI and a local changelog run fetch it once.
#
# Usage: bash scripts/get-extract-changes.sh
#   EXTRACT_CHANGES_SOURCE=<file>  copy a local file instead of downloading
#   EXTRACT_CHANGES_URL=<url>      override the default docext main URL
# Exit: 0 written, 2 cannot run.
set -u
cd "$(dirname "$0")/.." || exit 2

target=scripts/docext-extract-changes.lua
tmp=$(mktemp) || { echo "cannot create a temporary file" >&2; exit 2; }
empty=$(mktemp) || { rm -f "$tmp"; echo "cannot create a temporary file" >&2; exit 2; }
trap 'rm -f "$tmp" "$empty"' EXIT

if [ -n "${EXTRACT_CHANGES_SOURCE:-}" ]; then
  cp "$EXTRACT_CHANGES_SOURCE" "$tmp" || {
    echo "cannot copy $EXTRACT_CHANGES_SOURCE" >&2; exit 2; }
else
  url=${EXTRACT_CHANGES_URL:-https://raw.githubusercontent.com/myhsia/docext/main/scripts/docext-extract-changes.lua}
  command -v curl >/dev/null 2>&1 || {
    echo "curl is not on the path" >&2; exit 2; }
  curl -fsSL "$url" -o "$tmp" || {
    echo "cannot download $url" >&2; exit 2; }
fi

command -v texlua >/dev/null 2>&1 || {
  echo "texlua is not on the path" >&2; exit 2; }
texlua "$tmp" --newest "$empty" >/dev/null || {
  echo "the downloaded extractor is not a valid Lua file" >&2; exit 2; }

mv "$tmp" "$target" || exit 2
printf 'Wrote %s\n' "$target"
