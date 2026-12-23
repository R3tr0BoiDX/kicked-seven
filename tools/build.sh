#!/bin/sh
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Build the installable package into DEST: the QML plus translations.
# Kickoff's installed catalogs are reused under our domain; po/<lang>.po adds our own strings.
# usage: [KICKOFF_LOCALE=/usr/share/locale] tools/build.sh DEST    (DEST is a folder, or a .plasmoid file to publish)
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
dest=$1
case $dest in *.plasmoid)
    file=$(realpath -m "$dest"); tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    "$0" "$tmp/package"; rm -f "$file"; mkdir -p "$(dirname "$file")"
    cd "$tmp/package" && python3 -m zipfile -c "$file" *
    exit;;
esac
locale=${KICKOFF_LOCALE:-/usr/share/locale}
# container images often leave the translations out
ls "$locale"/*/LC_MESSAGES/plasma_applet_org.kde.plasma.kickoff.mo >/dev/null 2>&1 \
    || { echo "build.sh: no Kickoff translations in $locale (they come with plasma-desktop)" >&2; exit 1; }
id=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['KPlugin']['Id'])" "$root/package/metadata.json")
rm -rf "$dest"; mkdir -p "$(dirname "$dest")"; cp -r "$root/package" "$dest"
cp -r "$root/LICENSE" "$root/LICENSES" "$dest" # the GPL wants a copy with every download
for mo in "$locale"/*/LC_MESSAGES/plasma_applet_org.kde.plasma.kickoff.mo; do
    lang=$(basename "$(dirname "$(dirname "$mo")")")
    out="$dest/contents/locale/$lang/LC_MESSAGES"; mkdir -p "$out"
    if [ -f "$root/po/$lang.po" ]; then
        msgunfmt "$mo" | msgcat --use-first "$root/po/$lang.po" - | msgfmt -o "$out/plasma_applet_$id.mo" -
    else
        cp "$mo" "$out/plasma_applet_$id.mo"
    fi
done
# our languages that have no installed Kickoff catalog
for po in "$root"/po/*.po; do
    lang=$(basename "$po" .po)
    out="$dest/contents/locale/$lang/LC_MESSAGES"
    [ -f "$out/plasma_applet_$id.mo" ] || { mkdir -p "$out"; msgfmt -o "$out/plasma_applet_$id.mo" "$po"; }
done
