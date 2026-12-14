#!/bin/sh
# Build and install (or upgrade) the widget for the current user.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
"$root/tools/build.sh" "$tmp/package"
kpackagetool6 -t Plasma/Applet -u "$tmp/package" 2>/dev/null || kpackagetool6 -t Plasma/Applet -i "$tmp/package"
