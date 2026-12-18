#!/bin/sh
# Public one-liner installer. Lives on the GitHub Pages site.
#   curl -fsSL https://qervas.github.io/huddrin-nio-download/install.sh | sh
set -eu

DEFAULT_REPO="Qervas/huddrin-nio-download"
REPO="${HUDDRIN_REPO:-$DEFAULT_REPO}"

case "$REPO" in
  OWNER/*|*OWNER*|"")
    echo "Set HUDDRIN_REPO=you/huddrin to the public releases repository." >&2
    exit 1
    ;;
esac

command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "tar is required" >&2; exit 1; }

API="https://api.github.com/repos/${REPO}/releases/latest"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "User-Agent: huddrin-install" \
  "$API" > "$TMP/release.json"

URL="$(sed -n 's/.*"browser_download_url": "\([^"]*huddrin-linux-x64[^"]*\.tar\.gz\)".*/\1/p' "$TMP/release.json" | head -n 1)"
if [ -z "$URL" ]; then
  echo "No Linux tarball in the latest release of ${REPO}." >&2
  exit 1
fi

echo "Downloading ${URL}"
curl -fL --retry 3 -o "$TMP/huddrin.tar.gz" "$URL"
tar -xzf "$TMP/huddrin.tar.gz" -C "$TMP"

INNER="$(find "$TMP" -name install.sh -not -path "$TMP/install.sh" | head -n 1)"
if [ -z "$INNER" ]; then
  echo "The release archive does not contain install.sh" >&2
  exit 1
fi

if command -v bash >/dev/null 2>&1; then
  bash "$INNER"
else
  sh "$INNER"
fi
