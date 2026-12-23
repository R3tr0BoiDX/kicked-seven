#!/bin/sh
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Build a .plasmoid without Plasma installed: Kickoff's translations come out of Ubuntu's plasma-desktop-data package,
# unpacked by hand because container images tell dpkg to leave translations out. Needs apt, gettext and python3.
# usage: tools/ci-build.sh kicked-seven.plasmoid
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(realpath -m "$1")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
(cd "$tmp" && apt-get download plasma-desktop-data)
dpkg-deb -x "$tmp"/plasma-desktop-data_*.deb "$tmp/data"
KICKOFF_LOCALE="$tmp/data/usr/share/locale" "$root/tools/build.sh" "$out"
