#!/bin/sh
# Print HTML files under output/ (except _private/) to output/pdf/ (same relative paths), using headless Chrome, Edge, or Chromium.
# Usage: html-to-pdf.sh            standard outputs only (skips output/variations/)
#        html-to-pdf.sh extended   only the outputs under output/variations/
# Set BROWSER=/path/to/browser to choose a specific one.
set -eu
cd "$(dirname "$0")/.."

find_browser() {
  for b in \
    "${BROWSER:-}" \
    "${PROGRAMFILES:-}/Google/Chrome/Application/chrome.exe" \
    "${LOCALAPPDATA:-}/Google/Chrome/Application/chrome.exe" \
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe" \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    google-chrome chromium chromium-browser microsoft-edge
  do
    if [ -n "$b" ] && command -v "$b" >/dev/null 2>&1; then
      echo "$b"
      return
    fi
  done
  echo "No Chrome, Edge, or Chromium found. Install one, or set BROWSER=/path/to/it." >&2
  return 1
}

browser=$(find_browser)
# A throwaway profile keeps this from clashing with a browser that is already open
profile=$(mktemp -d)
trap 'rm -rf "$profile" 2>/dev/null || true' EXIT

# The browser needs C:/... style paths on Windows
native() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi
}
root=$(native "$PWD")
profile_native=$(native "$profile")

if [ "${1:-}" = "extended" ]; then
  search="output/variations"
  exclude="output/pdf/*"
else
  search="output"
  exclude="output/variations/*"
fi

find "$search" -name '*.html' ! -path 'output/pdf/*' ! -path "$exclude" ! -path '*/_private/*' | while IFS= read -r html; do
  rel=${html#output/}
  pdf="output/pdf/${rel%.html}.pdf"
  mkdir -p "$(dirname "$pdf")"
  # Remove the old copy first, so a failed print can't pass as success
  rm -f "$pdf"
  "$browser" --headless --disable-gpu --user-data-dir="$profile_native" --no-pdf-header-footer \
    --print-to-pdf="$root/$pdf" "file:///${root#/}/$html" </dev/null >/dev/null 2>&1 || true
  if [ ! -s "$pdf" ]; then
    echo "Failed to create $pdf" >&2
    exit 1
  fi
  echo "$pdf"
done
