#!/bin/sh
# Build the installable package into DEST: the QML plus translations.
# Kickoff's installed catalogs are reused under our domain; po/<lang>.po adds our own strings.
# usage: tools/build.sh DEST
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
dest=$1
id=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['KPlugin']['Id'])" "$root/package/metadata.json")
rm -rf "$dest"; mkdir -p "$(dirname "$dest")"; cp -r "$root/package" "$dest"
for mo in /usr/share/locale/*/LC_MESSAGES/plasma_applet_org.kde.plasma.kickoff.mo; do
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
